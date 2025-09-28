import SwiftUI

struct TranscriptionOverlayView: View {
    @Environment(\.designSystem) private var ds
    let lines: [String]

    private let opacities: [Double] = [0.25, 0.55, 0.75, 0.90, 1.0]

    var body: some View {
        ZStack {
            VStack(spacing: ds.spacing.sm) {
                ForEach(0..<8, id: \.self) { i in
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
            .animation(.easeInOut(duration: 0.25), value: lines)
        }
    }
}

#Preview {
    return TranscriptionOverlayView(lines: ["older oldest text", "older text", "middle text group", "newer text group", "current five words here"]) 
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}
