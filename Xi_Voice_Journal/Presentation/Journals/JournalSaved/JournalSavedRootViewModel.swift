import SwiftUI
import AVFoundation
import Combine

@MainActor
protocol JournalSavedRootViewModeling: ObservableObject {
    var filename: String { get }
    var transcript: String { get }
    var isPlaying: Bool { get }
    var progress: Double { get }
    func onAppear()
    func togglePlay()
}

@MainActor
final class JournalSavedRootViewModel: NSObject, JournalSavedRootViewModeling, AVAudioPlayerDelegate {
    @Published private(set) var filename: String
    @Published private(set) var transcript: String
    @Published private(set) var promptTitle: String
    @Published private(set) var generatedTitle: String
    @Published private(set) var isPlaying: Bool = false
    @Published private(set) var progress: Double = 0

    private var player: AVAudioPlayer?
    private var displayLink: CADisplayLink?

    @Published private(set) var promptText: String = ""

    init(filename: String, transcript: String, promptTitle: String, generatedTitle: String, promptText: String) {
        self.filename = filename
        self.transcript = transcript
        self.promptTitle = promptTitle
        self.generatedTitle = generatedTitle
        self.promptText = promptText
    }

    func onAppear() {
        setupPlayer()
    }

    func togglePlay() {
        guard let player else { return }
        if player.isPlaying {
            player.pause()
            isPlaying = false
        } else {
            player.play()
            isPlaying = true
        }
    }

    private func setupPlayer() {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        let url = dir?.appendingPathComponent(filename)
        guard let url else { return }
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.delegate = self
            player?.prepareToPlay()
            startDisplayLink()
        } catch {
            // ignore
        }
    }

    private func startDisplayLink() {
        displayLink?.invalidate()
        displayLink = CADisplayLink(target: self, selector: #selector(tick))
        displayLink?.add(to: .main, forMode: .common)
    }

    @objc private func tick() {
        guard let player else { return }
        if player.duration > 0 {
            progress = player.currentTime / player.duration
        } else {
            progress = 0
        }
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        isPlaying = false
        progress = 1.0
    }
}
