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

    var onEndConfirmed: (() -> Void)?
    var onContinueRecording: (() -> Void)?

    private let recordingService: AudioRecordingServicing

    init(selectedPrompt: JournalPrompt, recordingService: AudioRecordingServicing) {
        self.prompt = selectedPrompt
        self.recordingService = recordingService
        self.recordingService.onEvent = { [weak self] event in
            guard let self else { return }
            self.handle(event: event)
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
            }
        case .stopped:
            // handled in stop completion to capture filename
            break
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
}
