import SwiftUI
import Combine

@MainActor
protocol OnboardingRouterProtocol: ObservableObject {
    var path: NavigationPath { get set }
    func goToCaptureName()
    func pop()
    func reset()
}

enum OnboardingRoute: Hashable {
    case captureName
    case choosePrompt
    case journalInfo(JournalPrompt)
    case journal(JournalPrompt)
}

@MainActor
final class OnboardingRouter: OnboardingRouterProtocol {
    @Published var path: NavigationPath = .init()

    func goToCaptureName() {
        path.append(OnboardingRoute.captureName)
    }

    func goToChoosePrompt() {
        path.append(OnboardingRoute.choosePrompt)
    }

    func goToJournalInfo(prompt: JournalPrompt) {
        path.append(OnboardingRoute.journalInfo(prompt))
    }

    func goToJournal(prompt: JournalPrompt) {
        path.append(OnboardingRoute.journal(prompt))
    }

    func pop() {
        if !path.isEmpty { path.removeLast() }
    }

    func reset() { path = .init() }
}
