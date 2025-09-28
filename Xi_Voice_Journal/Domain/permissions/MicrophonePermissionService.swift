import Foundation
import AVFoundation

@MainActor
protocol MicrophonePermissionServicing {
    /// Checks current microphone permission; if undetermined, requests it.
    /// - Parameter completion: Called on the main actor with the final decision.
    func checkAndRequest(completion: @escaping (_ granted: Bool) -> Void)

    /// Async/await convenience wrapper returning the final decision.
    func checkAndRequest() async -> Bool
}

@MainActor
final class MicrophonePermissionService: MicrophonePermissionServicing {
    func checkAndRequest(completion: @escaping (_ granted: Bool) -> Void) {
        let session = AVAudioSession.sharedInstance()
        switch session.recordPermission {
        case .granted:
            completion(true)
        case .denied:
            completion(false)
        case .undetermined:
            session.requestRecordPermission { granted in
                // Ensure callback returns on the main actor
                Task { @MainActor in completion(granted) }
            }
        @unknown default:
            completion(false)
        }
    }

    func checkAndRequest() async -> Bool {
        await withCheckedContinuation { continuation in
            checkAndRequest { granted in
                continuation.resume(returning: granted)
            }
        }
    }
}

