import SwiftUI

struct MiniAudioPlayerView: View {
    @Environment(\.designSystem) private var ds
    @StateObject private var vm: MiniAudioPlayerViewModel

    init(filename: String) {
        _vm = StateObject(wrappedValue: MiniAudioPlayerViewModel(filename: filename))
    }

    var body: some View {
        HStack(spacing: ds.spacing.md) {
            Button(action: { vm.toggle() }) {
                Image(systemName: vm.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(ds.palette.backgroundPrimary)
                    .frame(width: 36, height: 36)
                    .background(ds.gradientGoldAccent().clipShape(Circle()))
            }
            Slider(value: Binding(get: { vm.progress }, set: { _ in }), in: 0...1)
                .tint(ds.palette.textAccent)
        }
    }
}

#Preview {
    MiniAudioPlayerView(filename: "Journal 2025-09-29 12-00-00.m4a")
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}

