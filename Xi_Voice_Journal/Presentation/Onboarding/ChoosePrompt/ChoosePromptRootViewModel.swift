import SwiftUI
import Combine

struct JournalPrompt: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let subtitle: String
}

@MainActor
protocol ChoosePromptRootViewModeling: ObservableObject {
    var prompts: [JournalPrompt] { get }
    var selected: JournalPrompt? { get }
    var isValid: Bool { get }
    func onAppear()
    func select(_ prompt: JournalPrompt)
}

@MainActor
final class ChoosePromptRootViewModel: ChoosePromptRootViewModeling {
    @Published private(set) var prompts: [JournalPrompt] = []
    @Published private(set) var selected: JournalPrompt? = nil

    var isValid: Bool { selected != nil }

    func onAppear() {
        if prompts.isEmpty {
            prompts = [
                JournalPrompt(title: "Gratitude", subtitle: "What are three things you're grateful for today?"),
                JournalPrompt(title: "Reflection", subtitle: "What stood out for you today and why?"),
                JournalPrompt(title: "Focus", subtitle: "What is one intention for tomorrow?"),
                JournalPrompt(title: "Emotions", subtitle: "Name what you’re feeling and what sparked it."),
                JournalPrompt(title: "Wins", subtitle: "One small win worth celebrating today."),
            ]
        }
    }

    func select(_ prompt: JournalPrompt) {
        withAnimation(.easeInOut(duration: 0.15)) {
            selected = prompt
        }
    }
}

