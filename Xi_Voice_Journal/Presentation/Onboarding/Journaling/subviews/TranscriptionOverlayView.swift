import SwiftUI

struct TranscriptionOverlayView: View {
    @Environment(\.designSystem) private var ds
    let partial: String
    let items: [JournalingRootViewModel.TranscribedItem]

    var body: some View {
        ZStack {
            VStack(spacing: ds.spacing.sm) {
                if !partial.isEmpty {
                    Text(partial)
                        .font(.ds(ds.typography.sizeHeading, weight: ds.typography.weightSemibold, family: ds.typography.familyPrimary))
                        .foregroundStyle(ds.palette.textPrimary)
                        .multilineTextAlignment(.center)
                        .transition(.scale.combined(with: .opacity))
                }

                let enumerated = Array(items.enumerated())
                ForEach(enumerated, id: \.element.id) { index, item in
                    Text(item.text)
                        .font(.ds(ds.typography.sizeBody, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                        .foregroundStyle(ds.palette.textSecondary)
                        .multilineTextAlignment(.center)
                        .opacity(opacity(for: index, total: enumerated.count))
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .frame(maxWidth: .infinity)
            .animation(.easeInOut(duration: 0.25), value: partial)
            .animation(.easeInOut(duration: 0.35), value: items)
        }
    }

    private func opacity(for index: Int, total: Int) -> Double {
        guard total > 1 else { return 1.0 }
        let minOpacity = 0.35
        let t = Double(index) / Double(max(total - 1, 1)) // 0..1
        return minOpacity + (1.0 - minOpacity) * t
    }
}

#Preview {
    let items = [JournalingRootViewModel.TranscribedItem(text: "Final line 1"), JournalingRootViewModel.TranscribedItem(text: "Final line 2")]
    return TranscriptionOverlayView(partial: "This is a partial...", items: items)
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}
