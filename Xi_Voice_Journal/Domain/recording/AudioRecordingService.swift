import Foundation

@MainActor
protocol AudioRecordingServicing: AnyObject {
    var onEvent: ((RecordingEvent) -> Void)? { get set }
    var onTranscriptionPartial: ((String) -> Void)? { get set }
    var onTranscriptionFinal: ((String) -> Void)? { get set }
    var isRecording: Bool { get }
    var isPaused: Bool { get }

    func start()
    func pause()
    func resume()
    func stop(completion: @escaping (String?) -> Void)
}

enum RecordingEvent {
    case started(filename: String)
    case paused
    case resumed
    case stopped(filename: String)
    case interrupted
    case interruptionEnded(shouldResume: Bool)
    case routeChanged
    case error(RecordingError)
}

enum RecordingError: Error {
    case permissionDenied
    case alreadyRecording
    case notRecording
    case setupFailed(String)
    case fileIOFailed(String)
    case unknown
}

@MainActor
final class AudioRecordingService: AudioRecordingServicing {
    private let driver: AudioRecorderDriving
    private let permissionService: MicrophonePermissionServicing
    private let transcriber: AudioToTextTranscribing?

    var onEvent: ((RecordingEvent) -> Void)?
    var onTranscriptionPartial: ((String) -> Void)?
    var onTranscriptionFinal: ((String) -> Void)?

    private(set) var isRecording: Bool = false
    private(set) var isPaused: Bool = false
    private var currentFileURL: URL?

    init(driver: AudioRecorderDriving, permissionService: MicrophonePermissionServicing, transcriber: AudioToTextTranscribing? = nil) {
        self.driver = driver
        self.permissionService = permissionService
        self.transcriber = transcriber
        self.driver.onEvent = { [weak self] event in self?.handle(driverEvent: event) }
    }

    func start() {
        guard !isRecording else {
            onEvent?(.error(.alreadyRecording)); return
        }
        permissionService.checkAndRequest { [weak self] granted in
            guard let self else { return }
            guard granted else { self.onEvent?(.error(.permissionDenied)); return }

            do {
                try self.driver.configureSession()
                let (url, filename) = self.makeNewFileURL()
                self.currentFileURL = url
                let settings = self.driver.defaultSettings()
                try self.driver.startRecording(to: url, settings: settings)
                self.isRecording = true
                self.isPaused = false
                self.onEvent?(.started(filename: filename))
                self.startTranscription()
            } catch {
                self.onEvent?(.error(.setupFailed(error.localizedDescription)))
            }
        }
    }

    func pause() {
        guard isRecording, !isPaused else { return }
        driver.pause()
        isPaused = true
        onEvent?(.paused)
        transcriber?.pause()
    }

    func resume() {
        guard isRecording, isPaused else { return }
        driver.resume()
        isPaused = false
        onEvent?(.resumed)
        startTranscription()
    }

    func stop(completion: @escaping (String?) -> Void) {
        guard isRecording else { onEvent?(.error(.notRecording)); completion(nil); return }
        let url = driver.stop()
        isRecording = false
        isPaused = false
        transcriber?.stop()
        guard let url else { onEvent?(.error(.fileIOFailed("Missing URL"))); completion(nil); return }
        let filename = url.lastPathComponent
        onEvent?(.stopped(filename: filename))
        completion(filename)
    }

    private func makeNewFileURL() -> (URL, String) {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH-mm-ss"
        let stamp = formatter.string(from: Date())
        let filename = "Journal \(stamp).m4a"
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let url = dir.appendingPathComponent(filename)
        return (url, filename)
    }

    private func handle(driverEvent: AudioRecorderDriverEvent) {
        switch driverEvent {
        case .started: break // already emitted from start()
        case .paused: onEvent?(.paused)
        case .resumed: onEvent?(.resumed)
        case .stopped(let url): onEvent?(.stopped(filename: url.lastPathComponent))
        case .interruptedBegan: onEvent?(.interrupted)
        case .interruptedEnded(let shouldResume): onEvent?(.interruptionEnded(shouldResume: shouldResume))
        case .routeChanged: onEvent?(.routeChanged)
        case .error:
            onEvent?(.error(.unknown))
        }
    }

    private func startTranscription() {
        guard let transcriber else { return }
        transcriber.onPartial = { [weak self] text in self?.onTranscriptionPartial?(text) }
        transcriber.onFinal = { [weak self] text in self?.onTranscriptionFinal?(text) }
        transcriber.onError = { [weak self] _ in /* ignore for UI flow */ self?.onTranscriptionPartial?("") }
        transcriber.start()
    }
}
