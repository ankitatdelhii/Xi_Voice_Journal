import Foundation

@MainActor
protocol AudioToTextTranscribing: AnyObject {
    var onPartial: ((String) -> Void)? { get set }
    var onFinal: ((String) -> Void)? { get set }
    var onError: ((Error) -> Void)? { get set }

    func start()
    func pause()
    func stop()
}

