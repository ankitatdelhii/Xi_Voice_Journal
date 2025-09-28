import Foundation
import AVFoundation

@MainActor
protocol AudioRecorderDriving: AnyObject {
    var isRecording: Bool { get }
    var isPaused: Bool { get }
    var onEvent: ((AudioRecorderDriverEvent) -> Void)? { get set }

    func configureSession() throws
    func defaultSettings() -> [String: Any]
    func startRecording(to url: URL, settings: [String: Any]) throws
    func pause()
    func resume()
    func stop() -> URL?
}

enum AudioRecorderDriverEvent {
    case started
    case paused
    case resumed
    case stopped(URL)
    case interruptedBegan
    case interruptedEnded(shouldResume: Bool)
    case routeChanged
    case error(Error)
}

@MainActor
final class AVAudioRecorderDriver: NSObject, AudioRecorderDriving {
    private var recorder: AVAudioRecorder?
    private(set) var isRecording: Bool = false
    private(set) var isPaused: Bool = false
    var onEvent: ((AudioRecorderDriverEvent) -> Void)?

    private var interruptionObserver: Any?
    private var routeObserver: Any?

    override init() {
        super.init()
        observeNotifications()
    }

    deinit {
        if let token = interruptionObserver { NotificationCenter.default.removeObserver(token) }
        if let token = routeObserver { NotificationCenter.default.removeObserver(token) }
    }

    func configureSession() throws {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.record, mode: .default, options: [.duckOthers])
            try session.setActive(true, options: [])
        } catch {
            throw error
        }
    }

    func startRecording(to url: URL, settings: [String: Any]) throws {
        do {
            recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder?.delegate = self
            recorder?.isMeteringEnabled = true
            guard recorder?.record() == true else {
                throw NSError(domain: "AudioRecorder", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to start recording"])
            }
            isRecording = true
            isPaused = false
            onEvent?(.started)
        } catch {
            onEvent?(.error(error))
            throw error
        }
    }

    func defaultSettings() -> [String : Any] {
        return [
            AVFormatIDKey: kAudioFormatMPEG4AAC,
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
    }

    func pause() {
        guard isRecording, !isPaused else { return }
        recorder?.pause()
        isPaused = true
        onEvent?(.paused)
    }

    func resume() {
        guard isRecording, isPaused else { return }
        if recorder?.record() == true {
            isPaused = false
            onEvent?(.resumed)
        }
    }

    func stop() -> URL? {
        guard isRecording else { return nil }
        isRecording = false
        isPaused = false
        let url = recorder?.url
        recorder?.stop()
        recorder = nil
        if let url { onEvent?(.stopped(url)) }
        return url
    }

    private func observeNotifications() {
        interruptionObserver = NotificationCenter.default.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] note in
            guard let self else { return }
            guard let info = note.userInfo,
                  let typeVal = info[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: typeVal) else { return }
            switch type {
            case .began:
                onEvent?(.interruptedBegan)
            case .ended:
                var shouldResume = false
                if let optionVal = info[AVAudioSessionInterruptionOptionKey] as? UInt {
                    let options = AVAudioSession.InterruptionOptions(rawValue: optionVal)
                    shouldResume = options.contains(.shouldResume)
                }
                onEvent?(.interruptedEnded(shouldResume: shouldResume))
            @unknown default:
                break
            }
        }

        routeObserver = NotificationCenter.default.addObserver(forName: AVAudioSession.routeChangeNotification, object: nil, queue: .main) { [weak self] _ in
            self?.onEvent?(.routeChanged)
        }
    }
}

extension AVAudioRecorderDriver: AVAudioRecorderDelegate {
    nonisolated func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        guard let error else { return }
        Task { @MainActor [weak self] in
            self?.onEvent?(.error(error))
        }
    }
}
