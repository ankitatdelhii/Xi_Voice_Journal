import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
    let design: any DesignSystemProtocol

    func makeBody(configuration: Configuration) -> some View {
        let tokens = design.buttonTokens.primary
        let colors = TokenParsing.gradientColors(
            from: tokens.background,
            fallback1: design.palette.accentGold,
            fallback2: design.palette.accentBrightGold
        )
        let minH = TokenParsing.px(tokens.minHeight) ?? 48
        let corner = TokenParsing.px(tokens.borderRadius) ?? 24
        let (shadowColor, radius, x, y) = design.shadowButton()

        return configuration.label
            .font(.ds(TokenParsing.px(tokens.fontSize) ?? design.typography.sizeBody,
                      weight: design.typography.weightSemibold,
                      family: design.typography.familyPrimary))
            .foregroundStyle(TokenParsing.firstColor(from: tokens.color) ?? Color.black)
            .frame(maxWidth: .infinity, minHeight: minH)
            .padding(.vertical, 0)
            .background(
                LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                    .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            )
            .shadow(color: shadowColor, radius: radius, x: x, y: y)
            .opacity(configuration.isPressed ? 0.95 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    let design: any DesignSystemProtocol

    func makeBody(configuration: Configuration) -> some View {
        let tokens = design.buttonTokens.secondary
        let corner = TokenParsing.px(tokens.borderRadius) ?? 24
        let strokeColor = TokenParsing.firstColor(from: tokens.border) ?? design.palette.accentGold
        let fg = TokenParsing.firstColor(from: tokens.color) ?? design.palette.accentGold
        let minH = TokenParsing.px(tokens.minHeight) ?? 44

        return configuration.label
            .font(.ds(TokenParsing.px(tokens.fontSize) ?? design.typography.sizeBody,
                      weight: design.typography.weightMedium,
                      family: design.typography.familyPrimary))
            .foregroundStyle(fg)
            .frame(maxWidth: .infinity, minHeight: minH)
            .padding(.vertical, 0)
            .overlay(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .stroke(strokeColor, lineWidth: 1)
            )
            .background(
                (TokenParsing.firstColor(from: tokens.background) ?? Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            )
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.12), value: configuration.isPressed)
    }
}

