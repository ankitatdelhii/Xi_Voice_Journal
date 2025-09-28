import Foundation
import AVFoundation
import Speech

@MainActor
final class SpeechAudioToTextService: AudioToTextTranscribing {
    var onPartial: ((String) -> Void)?
    var onFinal: ((String) -> Void)?
    var onError: ((Error) -> Void)?

    private let audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let recognizer: SFSpeechRecognizer?

    init(locale: Locale = Locale.current) {
        self.recognizer = SFSpeechRecognizer(locale: locale)
    }

    func start() {
        requestPermissionsIfNeeded { [weak self] granted in
            guard let self else { return }
            guard granted, let recognizer = self.recognizer, recognizer.isAvailable else { return }
            self.beginSession()
        }
    }

    func pause() {
        // Simplest approach: stop the current stream without emitting final
        stop()
    }

    func stop() {
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
    }

    private func beginSession() {
        stop()

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        self.recognitionRequest = request

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)
        }

        do {
            try AVAudioSession.sharedInstance().setCategory(.record, mode: .measurement, options: [.duckOthers, .allowBluetooth])
            try AVAudioSession.sharedInstance().setActive(true, options: .notifyOthersOnDeactivation)
            audioEngine.prepare()
            try audioEngine.start()
        } catch {
            onError?(error)
            return
        }

        guard let recognizer else { return }
        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }
            if let error {
                self.onError?(error)
                return
            }
            guard let result else { return }
            if result.isFinal {
                self.onFinal?(result.bestTranscription.formattedString)
            } else {
                self.onPartial?(result.bestTranscription.formattedString)
            }
        }
    }

    private func requestPermissionsIfNeeded(completion: @escaping (Bool) -> Void) {
        switch SFSpeechRecognizer.authorizationStatus() {
        case .authorized:
            completion(true)
        case .denied, .restricted:
            completion(false)
        case .notDetermined:
            SFSpeechRecognizer.requestAuthorization { status in
                Task { @MainActor in
                    completion(status == .authorized)
                }
            }
        @unknown default:
            completion(false)
        }
    }
}

