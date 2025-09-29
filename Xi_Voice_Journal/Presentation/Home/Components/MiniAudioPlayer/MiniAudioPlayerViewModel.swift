import SwiftUI
import AVFoundation
import Combine

@MainActor
final class MiniAudioPlayerViewModel: NSObject, ObservableObject, AVAudioPlayerDelegate {
    @Published var isPlaying: Bool = false
    @Published var progress: Double = 0

    private var player: AVAudioPlayer?
    private var displayLink: CADisplayLink?
    private let filename: String

    init(filename: String) {
        self.filename = filename
        super.init()
        setupPlayer()
    }

    func toggle() {
        guard let player else { return }
        if player.isPlaying { player.pause(); isPlaying = false } else { player.play(); isPlaying = true }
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

