import SwiftUI
import Combine

@MainActor
protocol JournalInfoRootViewModeling: ObservableObject {
    var title: String { get }
    var message: String { get }
    var permissionNote: String { get }
    var hasAppeared: Bool { get }
    func onAppear()
    func onEnableTap()
}

@MainActor
final class JournalInfoRootViewModel: JournalInfoRootViewModeling {
    @Published private(set) var title: String
    @Published private(set) var message: String
    @Published private(set) var permissionNote: String
    @Published private(set) var hasAppeared: Bool = false

    var didTapEnable: (() -> Void)?

    init(
        title: String = "Your Journal, Your Privacy",
        message: String = "All your entries live on your device. We do not store your data on servers. Feel free to express everything and anything.",
        permissionNote: String = "We need your microphone permission to start your voice journal."
    ) {
        self.title = title
        self.message = message
        self.permissionNote = permissionNote
    }

    func onAppear() {
        withAnimation(.easeOut(duration: 0.35)) { hasAppeared = true }
    }

    func onEnableTap() {
        didTapEnable?()
    }
}

