import SwiftUI
import Combine

@MainActor
final class AppRouter: ObservableObject {
    enum Route { case onboarding, home }
    @Published var route: Route = .onboarding
}
