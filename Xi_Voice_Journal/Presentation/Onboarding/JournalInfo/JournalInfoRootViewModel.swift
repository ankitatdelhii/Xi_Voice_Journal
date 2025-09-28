import SwiftUI
import Combine
import os

@MainActor
protocol JournalInfoRootViewModeling: ObservableObject {
    var title: String { get }
    var message: String { get }
    var permissionNote: String { get }
    var hasAppeared: Bool { get }
    var onPermissionGranted: (() -> Void)? { get set }
    func onAppear()
    func onEnableTap()
}

@MainActor
final class JournalInfoRootViewModel: JournalInfoRootViewModeling {
    @Published private(set) var title: String
    @Published private(set) var message: String
    @Published private(set) var permissionNote: String
    @Published private(set) var hasAppeared: Bool = false
    @Published var showSettingsAlert: Bool = false
    var onPermissionGranted: (() -> Void)?

    private let permissionService: MicrophonePermissionServicing
    private let logger = Logger(subsystem: "Xi_Voice_Journal", category: "Permissions")

    init(
        permissionService: MicrophonePermissionServicing,
        title: String = "Your Journal, Your Privacy",
        message: String = "All your entries live on your device. We do not store your data on servers. Feel free to express everything and anything.",
        permissionNote: String = "We need your microphone permission to start your voice journal."
    ) {
        self.permissionService = permissionService
        self.title = title
        self.message = message
        self.permissionNote = permissionNote
    }

    func onAppear() {
        withAnimation(.easeOut(duration: 0.35)) { hasAppeared = true }
    }

    func onEnableTap() {
        permissionService.checkAndRequest { [weak self] granted in
            guard let self else { return }
            if granted {
                self.logger.info("Microphone permission granted")
                print("permission granted")
                self.onPermissionGranted?()
            } else {
                self.logger.info("Microphone permission denied")
                print("permission denied")
                self.showSettingsAlert = true
            }
        }
    }
}
