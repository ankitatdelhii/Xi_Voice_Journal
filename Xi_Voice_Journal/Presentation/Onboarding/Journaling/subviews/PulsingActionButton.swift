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

    // Sizing: ensure diameter never below text + 20; keep a comfy default.
    private var minWidth: CGFloat { textWidth + 20 }
    private var baseWidth: CGFloat { max(minWidth, 200) }
    private var baseDiameter: CGFloat { baseWidth } // use rectangle width as min circle diameter

    var body: some View {
        ZStack {
            // Outer pulsing ring (circular)
            Circle()
                .stroke(ds.gradientGoldAccent(), lineWidth: 3)
                .frame(
                    width: baseDiameter * (animate ? 1.12 : 1.0),
                    height: baseDiameter * (animate ? 1.12 : 1.0)
                )
                .opacity(animate ? 0.35 : 0.18)

            // Base button circle
            Button(action: action) {
                ZStack {
                    Circle().fill(ds.gradientGoldAccent())
                    Text(title)
                        .font(.ds(ds.typography.sizeHeading, weight: ds.typography.weightSemibold, family: ds.typography.familyPrimary))
                        .foregroundStyle(ds.palette.backgroundPrimary)
                        ._measureWidth($textWidth)
                }
            }
            .frame(width: baseDiameter, height: baseDiameter)
            .contentShape(Circle())
            .shadow(color: ds.palette.accentGold.opacity(0.25), radius: 18, x: 0, y: 8)
            .scaleEffect(animate ? 1.04 : 1.0)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) { animate = true }
        }
    }
}

#Preview {
    PulsingActionButton(title: "Start Journal", action: {})
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}
