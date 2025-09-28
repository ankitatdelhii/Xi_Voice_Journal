import SwiftUI
import Combine

@MainActor
protocol JournalingRootViewModeling: ObservableObject {
    var prompt: JournalPrompt { get }
    var isRecording: Bool { get }
    var isPaused: Bool { get }
    var showEndConfirmation: Bool { get }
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

    var onEndConfirmed: (() -> Void)?
    var onContinueRecording: (() -> Void)?

    init(selectedPrompt: JournalPrompt) {
        self.prompt = selectedPrompt
    }

    func onAppear() { }

    func startRecording() {
        isRecording = true
        isPaused = false
    }

    func togglePause() {
        guard isRecording else { return }
        isPaused.toggle()
    }

    func requestEnd() {
        guard isRecording else { return }
        showEndConfirmation = true
    }

    func confirmEnd() {
        showEndConfirmation = false
        isRecording = false
        isPaused = false
        onEndConfirmed?()
    }

    func continueRecording() {
        showEndConfirmation = false
        onContinueRecording?()
    }
}
