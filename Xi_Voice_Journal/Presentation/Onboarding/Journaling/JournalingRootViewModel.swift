import SwiftUI
import Combine

@MainActor
protocol JournalingRootViewModeling: ObservableObject {
    var prompt: JournalPrompt { get }
    func onAppear()
}

@MainActor
final class JournalingRootViewModel: JournalingRootViewModeling {
    @Published private(set) var prompt: JournalPrompt

    init(selectedPrompt: JournalPrompt) {
        self.prompt = selectedPrompt
    }

    func onAppear() { }
}

