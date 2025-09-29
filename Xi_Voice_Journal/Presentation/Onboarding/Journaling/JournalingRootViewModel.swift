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

    private var journalHelper: JournalDataHelperProtocol?

    init(selectedPrompt: JournalPrompt, recordingService: AudioRecordingServicing, journalHelper: JournalDataHelperProtocol? = nil) {
        self.prompt = selectedPrompt
        self.recordingService = recordingService
        self.journalHelper = journalHelper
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
                let transcript = (self.committedGroups + (self.currentGroupTokens.isEmpty ? [] : [self.currentGroupTokens.joined(separator: " ")])).joined(separator: " ")
                if let fname = filename {
                    let genTitle = Self.generateTitle(from: transcript, fallback: self.prompt.title)
                    self.savedSession = SavedSession(filename: fname, transcript: transcript, promptTitle: self.prompt.title, generatedTitle: genTitle, promptText: self.prompt.subtitle)
                    // Persist JournalEntry
                    let snippet = String(transcript.prefix(160))
                    try? self.journalHelper?.saveEntry(title: genTitle, snippet: snippet, filePath: fname, promptTitle: self.prompt.title, promptText: self.prompt.subtitle, transcript: transcript)
                }
                self.controlsLocked = false
                self.onEndConfirmed?()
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
            }
        case .paused:
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 500_000_000)
                self.isPaused = true
                self.unlockAfterDelay()
            }
        case .resumed:
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 500_000_000)
                self.isPaused = false
                self.unlockAfterDelay()
                self.sessionTokenOffset = 0
            }
        case .stopped:
            debugPrint("Stopped")
            // handled in stop completion to capture filename
        case .interrupted:
            // Treat as paused visually
            self.isPaused = true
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
        debugPrint("Partial Text is \(text)")
        partialText = text
        let tokens = tokenize(text)
        let needed = max(0, tokens.count - sessionTokenOffset)
        if needed > 0 {
            let newTokens = Array(tokens.suffix(needed))
            appendTokens(newTokens)
            sessionTokenOffset += needed
        }
        updateDisplayLines()
        refreshWaveActive()
    }

    private func handleFinal(_ text: String) {
        debugPrint("Final Text is \(text)")
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        // Use final text to ensure tokens are accounted for current session
        let tokens = tokenize(trimmed)
        let needed = max(0, tokens.count - sessionTokenOffset)
        if needed > 0 {
            let newTokens = Array(tokens.suffix(needed))
            appendTokens(newTokens)
            sessionTokenOffset += needed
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

    // Saved session
    @Published var savedSession: SavedSession?
    struct SavedSession: Identifiable {
        let id = UUID()
        let filename: String
        let transcript: String
        let promptTitle: String
        let generatedTitle: String
        let promptText: String
        init(filename: String, transcript: String, promptTitle: String, generatedTitle: String, promptText: String) {
            self.filename = filename
            self.transcript = transcript
            self.promptTitle = promptTitle
            self.generatedTitle = generatedTitle
            self.promptText = promptText
        }
    }

    private static func generateTitle(from text: String, fallback: String) -> String {
        let words = text.split{ !$0.isLetter }.map(String.init)
        let slice = words.prefix(6).joined(separator: " ")
        let base = slice.isEmpty ? fallback : slice
        return base.prefix(1).uppercased() + base.dropFirst()
    }

    private func tokenize(_ text: String) -> [String] {
        text.split{ $0.isWhitespace }.map(String.init)
    }

    // @MainActor to the function to prevent race conditions
    @MainActor
    private func refreshWaveActive() {
        isWaveActive = true
        
        idleTask?.cancel()
        idleTask = Task {
            do {
                // Wait for 2 seconds. This will throw a CancellationError if the task is cancelled.
                try await Task.sleep(for: .seconds(2))
                
                // If the sleep completes without being cancelled, set the wave to inactive.
                isWaveActive = false
            } catch {
                // The task was cancelled, which is the expected behavior for debouncing.
                // No action is needed here.
            }
        }
    }
}
