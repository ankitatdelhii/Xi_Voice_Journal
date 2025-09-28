import SwiftUI
import Combine

// Protocol-first VM so the View can depend on the interface.
@MainActor
protocol IntroductionRootViewModeling: ObservableObject {
    var title: String { get }
    var subtitle: String { get }
    var features: [IntroFeature] { get }
    var hasAppeared: Bool { get }
    var path: NavigationPath { get set }

    func onAppear()
    func onGetStartedTap()
}

// UI model for features listed on the onboarding screen.
struct IntroFeature: Identifiable, Equatable {
    let id = UUID()
    let systemImage: String
    let title: String
    let description: String
}

// Concrete implementation colocated with protocol per project rules.
enum IntroductionRoute: Hashable {
    case captureName
}

@MainActor
final class IntroductionRootViewModel: IntroductionRootViewModeling {
    @Published private(set) var title: String
    @Published private(set) var subtitle: String
    @Published private(set) var features: [IntroFeature]
    @Published private(set) var hasAppeared: Bool = false
    @Published var path: NavigationPath = .init()

    // Output intent for navigation can be exposed as a closure to be wired by a coordinator/router
    var didTapGetStarted: (() -> Void)?

    init(
        title: String = "Voice Journal",
        subtitle: String = "Capture thoughts hands‑free. Organized. Searchable. Secure.",
        features: [IntroFeature] = [
            IntroFeature(systemImage: "waveform", title: "Hands‑free Recording", description: "Record your thoughts with a single tap."),
            IntroFeature(systemImage: "text.magnifyingglass", title: "Smart Transcripts", description: "Readable transcripts with quick search."),
            IntroFeature(systemImage: "lock.shield", title: "Privacy First", description: "Your entries stay on your device."),
        ]
    ) {
        self.title = title
        self.subtitle = subtitle
        self.features = features
    }

    func onAppear() {
        // Allow subtle animations to trigger
        withAnimation(.easeOut(duration: 0.45)) { hasAppeared = true }
    }

    func onGetStartedTap() {
        // Prefer navigation state over direct closure when possible
        path.append(IntroductionRoute.captureName)
        didTapGetStarted?()
    }
}
