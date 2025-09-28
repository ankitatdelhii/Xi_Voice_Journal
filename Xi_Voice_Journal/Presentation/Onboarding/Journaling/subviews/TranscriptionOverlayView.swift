import SwiftUI

struct TranscriptionOverlayView: View {
    @Environment(\.designSystem) private var ds
    let partial: String
    let items: [JournalingRootViewModel.TranscribedItem]

    private let opacities: [Double] = [0.25, 0.55, 0.75, 0.90, 1.0]

    var body: some View {
        let lines = computeFiveLines()
        return ZStack {
            VStack(spacing: ds.spacing.sm) {
                ForEach(0..<5, id: \.self) { i in
                    Text(lines[i])
                        .font(i == 4 ? .ds(ds.typography.sizeHeading, weight: ds.typography.weightSemibold, family: ds.typography.familyPrimary) : .ds(ds.typography.sizeBody, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                        .foregroundStyle(i == 4 ? ds.palette.textPrimary : ds.palette.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(1)
                        .opacity(opacities[i])
                        .frame(maxWidth: .infinity)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.25), value: partial)
            .animation(.easeInOut(duration: 0.35), value: items)
        }
    }

    private func computeFiveLines() -> [String] {
        // Build a token stream from all final items followed by current partial
        let finalText = items.map { $0.text }.joined(separator: " ")
        let combined = [finalText, partial].joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)
        let tokens = combined.split(whereSeparator: { $0.isWhitespace }).map(String.init)
        let lastTokens = Array(tokens.suffix(25))

        // Group into chunks of 5 words (oldest to newest)
        var groups: [String] = []
        var idx = 0
        while idx < lastTokens.count {
            let end = min(idx + 5, lastTokens.count)
            let slice = lastTokens[idx..<end]
            groups.append(slice.joined(separator: " "))
            idx = end
        }

        // Place groups bottom-aligned into 5 lines; top may be empty
        var lines = Array(repeating: "", count: 5)
        let gcount = groups.count
        for (i, g) in groups.enumerated() {
            let lineIndex = 5 - gcount + i
            if lineIndex >= 0 && lineIndex < 5 { lines[lineIndex] = g }
        }
        return lines
    }
}

#Preview {
    let items = [
        JournalingRootViewModel.TranscribedItem(text: "this is the very first final line here"),
        JournalingRootViewModel.TranscribedItem(text: "another example line appears just below"),
        JournalingRootViewModel.TranscribedItem(text: "more text to fill up the five lines"),
    ]
    return TranscriptionOverlayView(partial: "streaming partial words now", items: items)
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}
