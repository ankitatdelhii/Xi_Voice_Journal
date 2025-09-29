import SwiftUI
import AVFoundation
import Combine

@MainActor
final class JournalDetailRootViewModel: NSObject, ObservableObject, AVAudioPlayerDelegate {
    @Published private(set) var title: String
    @Published private(set) var promptTitle: String
    @Published private(set) var promptText: String
    @Published private(set) var dateString: String
    @Published private(set) var timeString: String
    @Published private(set) var transcript: String
    @Published private(set) var isPlaying: Bool = false
    @Published private(set) var progress: Double = 0

    private var player: AVAudioPlayer?
    private var displayLink: CADisplayLink?
    private let filename: String?

    init(entry: JournalEntry) {
        self.title = entry.title
        self.promptTitle = entry.promptTitle ?? ""
        self.promptText = entry.promptText ?? ""
        let df = DateFormatter(); df.dateStyle = .medium; df.timeStyle = .none
        self.dateString = df.string(from: entry.createdAt)
        let tf = DateFormatter(); tf.dateStyle = .none; tf.timeStyle = .short
        self.timeString = tf.string(from: entry.createdAt)
        self.transcript = entry.transcript ?? entry.snippet ?? ""
        self.filename = entry.filePath
    }

    func onAppear() { setupPlayer() }

    func togglePlay() {
        guard let player else { return }
        if player.isPlaying { player.pause(); isPlaying = false } else { player.play(); isPlaying = true }
    }

    private func setupPlayer() {
        guard let filename else { return }
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        let url = dir?.appendingPathComponent(filename)
        guard let url else { return }
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.delegate = self
            player?.prepareToPlay()
            startDisplayLink()
        } catch { }
    }

    private func startDisplayLink() {
        displayLink?.invalidate()
        displayLink = CADisplayLink(target: self, selector: #selector(tick))
        displayLink?.add(to: .main, forMode: .common)
    }

    @objc private func tick() {
        guard let player else { return }
        if player.duration > 0 { progress = player.currentTime / player.duration } else { progress = 0 }
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        isPlaying = false
        progress = 1.0
    }
}

