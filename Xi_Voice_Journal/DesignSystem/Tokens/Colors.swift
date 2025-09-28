import SwiftUI

struct Palette {
    let primaryDark: Color
    let primaryDarkGray: Color
    let primaryMediumGray: Color
    let primaryLightGray: Color

    let accentGold: Color
    let accentBrightGold: Color
    let accentWarmGold: Color

    let textPrimary: Color
    let textSecondary: Color
    let textTertiary: Color
    let textAccent: Color

    let backgroundPrimary: Color
    let backgroundSecondary: Color
    let backgroundCard: Color
    let backgroundOverlay: Color
}

extension Palette {
    static func from(tokens: ColorPaletteTokens) -> Palette {
        let p = tokens.primary
        let a = tokens.accent
        let t = tokens.text
        let b = tokens.background

        func color(_ s: String, fallback: Color) -> Color { (try? Color(hex: s)) ?? (try? Color(rgbaString: s)) ?? fallback }

        return Palette(
            primaryDark: color(p.dark, fallback: .black),
            primaryDarkGray: color(p.darkGray, fallback: .gray),
            primaryMediumGray: color(p.mediumGray, fallback: .gray.opacity(0.7)),
            primaryLightGray: color(p.lightGray, fallback: .gray.opacity(0.5)),
            accentGold: color(a.gold, fallback: .yellow),
            accentBrightGold: color(a.brightGold, fallback: .yellow),
            accentWarmGold: color(a.warmGold, fallback: .orange),
            textPrimary: color(t.primary, fallback: .white),
            textSecondary: color(t.secondary, fallback: .white.opacity(0.8)),
            textTertiary: color(t.tertiary, fallback: .white.opacity(0.6)),
            textAccent: color(t.accent, fallback: .yellow),
            backgroundPrimary: color(b.primary, fallback: .black),
            backgroundSecondary: color(b.secondary, fallback: .black.opacity(0.9)),
            backgroundCard: color(b.card, fallback: .gray.opacity(0.2)),
            backgroundOverlay: color(b.overlay, fallback: .black.opacity(0.8))
        )
    }
}

