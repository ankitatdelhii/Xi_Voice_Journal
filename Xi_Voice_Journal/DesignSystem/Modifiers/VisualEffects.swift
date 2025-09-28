import SwiftUI

struct GoldAccentStrokeModifier: ViewModifier {
    let design: any DesignSystemProtocol
    let lineWidth: CGFloat
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(design.gradientGoldAccent(), lineWidth: lineWidth)
            )
    }
}

extension View {
    func goldAccentStroke(lineWidth: CGFloat = 1, cornerRadius: CGFloat = 12, design: any DesignSystemProtocol) -> some View {
        modifier(GoldAccentStrokeModifier(design: design, lineWidth: lineWidth, cornerRadius: cornerRadius))
    }
}

