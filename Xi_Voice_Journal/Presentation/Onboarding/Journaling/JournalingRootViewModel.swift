import SwiftUI
import Combine

@MainActor
protocol JournalingRootViewModeling: ObservableObject {
    var prompt: JournalPrompt { get }
    var isRecording: Bool { get }
    var isPaused: Bool { get }
    var showEndConfirmation: Bool { get }
    var showSavedDialog: Bool { get }
    var savedFilename: String? { get }
    var startLocked: Bool { get }
    var controlsLocked: Bool { get }
    var onEndConfirmed: (() -> Void)? { get set }
    var onContinueRecording: (() -> Void)? { get set }
    func onAppear()
    func startRecording()
    func togglePause()
    func requestEnd()
    func confirmEnd()
    func continueRecording()
}

@MainActor
final class JournalingRootViewModel: JournalingRootViewModeling {
    @Published private(set) var prompt: JournalPrompt
    @Published private(set) var isRecording: Bool = false
    @Published private(set) var isPaused: Bool = false
    @Published private(set) var showEndConfirmation: Bool = false
    @Published private(set) var showSavedDialog: Bool = false
    @Published private(set) var savedFilename: String? = nil
    @Published private(set) var startLocked: Bool = false
    @Published private(set) var controlsLocked: Bool = false
    @Published private(set) var isWaveActive: Bool = false

    var onEndConfirmed: (() -> Void)?
    var onContinueRecording: (() -> Void)?

    private let recordingService: AudioRecordingServicing
    private var idleTask: Task<Void, Never>? = nil

    init(selectedPrompt: JournalPrompt, recordingService: AudioRecordingServicing) {
        self.prompt = selectedPrompt
        self.recordingService = recordingService
        self.recordingService.onEvent = { [weak self] event in
            guard let self else { return }
            self.handle(event: event)
        }
        self.recordingService.onTranscriptionPartial = { [weak self] text in
            self?.handlePartial(text)
        }
        self.recordingService.onTranscriptionFinal = { [weak self] text in
            self?.handleFinal(text)
        }
    }

    func onAppear() { }

    func startRecording() {
        guard !startLocked && !isRecording else { return }
        startLocked = true
        recordingService.start()
    }

    func togglePause() {
        guard isRecording, !controlsLocked else { return }
        controlsLocked = true
        if isPaused {
            recordingService.resume()
        } else {
            recordingService.pause()
        }
    }

    func requestEnd() {
        guard isRecording, !controlsLocked else { return }
        showEndConfirmation = true
    }

    func confirmEnd() {
        guard isRecording else { return }
        showEndConfirmation = false
        controlsLocked = true
        recordingService.stop { [weak self] filename in
            guard let self else { return }
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 500_000_000)
                self.isRecording = false
                self.isPaused = false
                self.savedFilename = filename
                self.showSavedDialog = true
                self.controlsLocked = false
                self.onEndConfirmed?()
                self.isWaveActive = false
                self.idleTask?.cancel(); self.idleTask = nil
            }
        }
    }

    func continueRecording() {
        showEndConfirmation = false
        onContinueRecording?()
    }

    private func unlockAfterDelay() {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 500_000_000)
            self.controlsLocked = false
            self.startLocked = false
        }
    }

    private func handle(event: RecordingEvent) {
        switch event {
        case .started:
            // Update UI after a smooth delay
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 500_000_000)
                self.isRecording = true
                self.isPaused = false
                self.startLocked = false
                self.sessionTokenOffset = 0
                self.isWaveActive = false
                self.idleTask?.cancel(); self.idleTask = nil
            }
        case .paused:
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 500_000_000)
                self.isPaused = true
                self.unlockAfterDelay()
                self.isWaveActive = false
                self.idleTask?.cancel(); self.idleTask = nil
            }
        case .resumed:
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 500_000_000)
                self.isPaused = false
                self.unlockAfterDelay()
                self.sessionTokenOffset = 0
                self.isWaveActive = false
                self.idleTask?.cancel(); self.idleTask = nil
            }
        case .stopped:
            // handled in stop completion to capture filename
            self.isWaveActive = false
            self.idleTask?.cancel(); self.idleTask = nil
        case .interrupted:
            // Treat as paused visually
            self.isPaused = true
            self.isWaveActive = false
        case .interruptionEnded(let shouldResume):
            if shouldResume && isRecording {
                // driver may have resumed; reflect state conservatively
                self.isPaused = false
            }
        case .routeChanged:
            break
        case .error:
            // unlock interactions on error
            self.controlsLocked = false
            self.startLocked = false
        }
    }

    // MARK: - Transcription handling
    @Published private(set) var partialText: String = ""
    @Published private(set) var finalItems: [TranscribedItem] = []
    @Published private(set) var displayLines: [String] = Array(repeating: "", count: 5)

    private var committedGroups: [String] = [] // groups of exactly 5 words (strings)
    private var currentGroupTokens: [String] = [] // building up to 5 words for bottom line
    private var sessionTokenOffset: Int = 0 // tokens consumed in current speech session

    struct TranscribedItem: Identifiable, Equatable {
        let id = UUID()
        let text: String
    }

    private func handlePartial(_ text: String) {
        partialText = text
        let tokens = tokenize(text)
        let needed = max(0, tokens.count - sessionTokenOffset)
        if needed > 0 {
            let newTokens = Array(tokens.suffix(needed))
            appendTokens(newTokens)
            sessionTokenOffset += needed
            refreshWaveActive()
        }
        updateDisplayLines()
    }

    private func handleFinal(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        // Use final text to ensure tokens are accounted for current session
        let tokens = tokenize(trimmed)
        let needed = max(0, tokens.count - sessionTokenOffset)
        if needed > 0 {
            let newTokens = Array(tokens.suffix(needed))
            appendTokens(newTokens)
            sessionTokenOffset += needed
            refreshWaveActive()
        }
        partialText = ""
        updateDisplayLines()
    }

    private func appendTokens(_ newTokens: [String]) {
        guard !newTokens.isEmpty else { return }
        currentGroupTokens.append(contentsOf: newTokens)
        while currentGroupTokens.count >= 5 {
            let group = currentGroupTokens.prefix(5).joined(separator: " ")
            committedGroups.append(group)
            currentGroupTokens.removeFirst(5)
        }
    }

    private func updateDisplayLines() {
        var lines = Array(repeating: "", count: 5)
        let lastFour = Array(committedGroups.suffix(4))
        let start = max(0, 4 - lastFour.count)
        for (i, g) in lastFour.enumerated() {
            lines[start + i] = g
        }
        lines[4] = currentGroupTokens.joined(separator: " ")
        withAnimation(.easeInOut(duration: 0.2)) {
            displayLines = lines
        }
    }

    private func tokenize(_ text: String) -> [String] {
        text.split{ $0.isWhitespace }.map(String.init)
    }

    private func refreshWaveActive() {
        isWaveActive = true
        idleTask?.cancel()
        idleTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            await MainActor.run { self?.isWaveActive = false }
        }
    }
}
