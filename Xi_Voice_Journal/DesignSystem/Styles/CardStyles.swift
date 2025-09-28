import SwiftUI

enum CardStyleKind { case promotional, stats, metric }

struct CardBackgroundModifier: ViewModifier {
    let design: any DesignSystemProtocol
    let kind: CardStyleKind

    func body(content: Content) -> some View {
        let tokens: ComponentsTokens.CardStyleTokens = {
            switch kind {
            case .promotional: return design.cardTokens.promotional
            case .stats: return design.cardTokens.stats
            case .metric: return design.cardTokens.metric
            }
        }()

        let corner = TokenParsing.px(tokens.borderRadius) ?? 16
        let padding = TokenParsing.px(tokens.padding) ?? design.spacing.md

        let background: AnyView = {
            if let bg = tokens.background, bg.contains("linear-gradient") {
                let colors = TokenParsing.gradientColors(from: bg, fallback1: design.palette.accentWarmGold, fallback2: design.palette.primaryDark)
                return AnyView(
                    LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
                )
            }
            let color = TokenParsing.firstColor(from: tokens.background) ?? design.palette.backgroundCard
            return AnyView(
                color.clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            )
        }()

        let (shadowColor, radius, x, y) = design.shadowCard()
        return content
            .padding(padding)
            .background(background)
            .shadow(color: shadowColor, radius: radius, x: x, y: y)
    }
}

extension View {
    func cardStyle(_ kind: CardStyleKind, design: any DesignSystemProtocol) -> some View {
        modifier(CardBackgroundModifier(design: design, kind: kind))
    }
}

