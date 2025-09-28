import SwiftUI

private struct _MeasureWidthKey: PreferenceKey { static var defaultValue: CGFloat = 0; static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) } }
private struct _MeasureWidth: ViewModifier { @Binding var width: CGFloat; func body(content: Content) -> some View { content.background(GeometryReader { proxy in Color.clear.preference(key: _MeasureWidthKey.self, value: proxy.size.width) }).onPreferenceChange(_MeasureWidthKey.self) { width = $0 } } }
private extension View { func _measureWidth(_ width: Binding<CGFloat>) -> some View { modifier(_MeasureWidth(width: width)) } }

struct PulsingActionButton: View {
    @Environment(\.designSystem) private var ds
    let title: String
    let action: () -> Void

    @State private var animate = false
    @State private var textWidth: CGFloat = 0

    private var minDiameter: CGFloat { textWidth + 20 }
    private var baseDiameter: CGFloat { max(minDiameter, 140) }

    var body: some View {
        ZStack {
            // Outer pulsing ring (does not affect tappable size)
            Circle()
                .stroke(ds.gradientGoldAccent(), lineWidth: 3)
                .frame(width: baseDiameter * (animate ? 1.15 : 1.0), height: baseDiameter * (animate ? 1.15 : 1.0))
                .opacity(animate ? 0.35 : 0.15)

            // Base button circle
            Button(action: action) {
                Text(title)
                    .font(.ds(ds.typography.sizeHeading, weight: ds.typography.weightSemibold, family: ds.typography.familyPrimary))
                    .foregroundStyle(ds.palette.backgroundPrimary)
                    .padding(.horizontal, ds.spacing.md)
                    .padding(.vertical, ds.spacing.sm)
                    ._measureWidth($textWidth)
                    .background(
                        Circle()
                            .fill(ds.gradientGoldAccent())
                    )
            }
            .frame(width: baseDiameter, height: baseDiameter)
            .contentShape(Circle())
            .shadow(color: ds.palette.accentGold.opacity(0.25), radius: 18, x: 0, y: 8)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

#Preview {
    PulsingActionButton(title: "Start Journal", action: {})
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}
