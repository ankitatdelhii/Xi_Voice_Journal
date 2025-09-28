import Foundation
import SwiftUI

// MARK: - Public Protocol

protocol DesignSystemProtocol {
    var palette: Palette { get }
    var typography: TypographyConfig { get }
    var spacing: SpacingScale { get }

    // Gradients
    func gradientPrimaryCard() -> LinearGradient
    func gradientGoldAccent() -> LinearGradient
    func gradientOverlay() -> LinearGradient

    // Shadows (color, radius, x, y)
    func shadowCard() -> (Color, CGFloat, CGFloat, CGFloat)
    func shadowButton() -> (Color, CGFloat, CGFloat, CGFloat)
    func shadowSubtle() -> (Color, CGFloat, CGFloat, CGFloat)

    // Raw component tokens for advanced usage
    var buttonTokens: ComponentsTokens.Buttons { get }
    var cardTokens: ComponentsTokens.Cards { get }
}

// MARK: - JSON-backed implementation

struct JSONDesignSystem: DesignSystemProtocol {
    let tokens: DesignSystemTokens

    var palette: Palette { .from(tokens: tokens.colorPalette) }
    var typography: TypographyConfig { .from(tokens: tokens.typography) }
    var spacing: SpacingScale { .from(tokens: tokens.layout.spacing) }
    var buttonTokens: ComponentsTokens.Buttons { tokens.components.buttons }
    var cardTokens: ComponentsTokens.Cards { tokens.components.cards }

    func gradientPrimaryCard() -> LinearGradient {
        let colors = TokenParsing.gradientColors(
            from: tokens.visualEffects.gradients.primaryCard,
            fallback1: palette.accentWarmGold,
            fallback2: palette.primaryDark
        )
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    func gradientGoldAccent() -> LinearGradient {
        let colors = TokenParsing.gradientColors(
            from: tokens.visualEffects.gradients.goldAccent,
            fallback1: palette.accentGold,
            fallback2: palette.accentBrightGold
        )
        return LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing)
    }

    func gradientOverlay() -> LinearGradient {
        let colors = TokenParsing.gradientColors(
            from: tokens.visualEffects.gradients.overlay,
            fallback1: .clear,
            fallback2: palette.backgroundOverlay
        )
        return LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)
    }

    func parseShadow(_ value: String) -> (Color, CGFloat, CGFloat, CGFloat) {
        // Very small parser for CSS-like shadow: "x y blur rgba(...)"
        // Defaults: color black 0.2, radius 8, x 0, y 4
        let parts = value.replacingOccurrences(of: "px", with: "").split(separator: " ")
        var x: CGFloat = 0, y: CGFloat = 4, blur: CGFloat = 8
        if parts.count >= 1, let v = Double(parts[0]) { x = CGFloat(v) }
        if parts.count >= 2, let v = Double(parts[1]) { y = CGFloat(v) }
        if parts.count >= 3, let v = Double(parts[2]) { blur = CGFloat(v) }
        let color = TokenParsing.firstColor(from: value) ?? Color.black.opacity(0.2)
        return (color, blur, x, y)
    }

    func shadowCard() -> (Color, CGFloat, CGFloat, CGFloat) { parseShadow(tokens.visualEffects.shadows.card) }
    func shadowButton() -> (Color, CGFloat, CGFloat, CGFloat) { parseShadow(tokens.visualEffects.shadows.button) }
    func shadowSubtle() -> (Color, CGFloat, CGFloat, CGFloat) { parseShadow(tokens.visualEffects.shadows.subtle) }
}

// MARK: - Default/fallback implementation

struct DefaultDesignSystem: DesignSystemProtocol {
    let inner: JSONDesignSystem

    static var fallback: DefaultDesignSystem {
        // Hardcode a minimal set mirroring design.json defaults
        let colors = ColorPaletteTokens(
            primary: .init(dark: "#1a1a1a", darkGray: "#2d2d2d", mediumGray: "#404040", lightGray: "#666666"),
            accent: .init(gold: "#d4af37", brightGold: "#ffd700", warmGold: "#b8860b"),
            text: .init(primary: "#ffffff", secondary: "#cccccc", tertiary: "#999999", accent: "#d4af37"),
            background: .init(primary: "#000000", secondary: "#1a1a1a", card: "#2d2d2d", overlay: "rgba(0,0,0,0.8)")
        )
        let typography = TypographyTokens(
            fontFamily: .init(primary: "SF Pro Display", secondary: "SF Pro Text"),
            sizes: .init(hero: "32px", title: "24px", heading: "18px", body: "16px", caption: "14px", small: "12px"),
            weights: .init(light: 300, regular: 400, medium: 500, semibold: 600, bold: 700)
        )
        let layout = LayoutTokens(spacing: .init(xs: "4px", sm: "8px", md: "16px", lg: "24px", xl: "32px", xxl: "48px"))
        let buttons = ComponentsTokens.Buttons(
            primary: .init(background: "#d4af37", color: "#000000", borderRadius: "24px", padding: "16px 32px", fontSize: "16px", fontWeight: 600, border: nil, minHeight: "48px"),
            secondary: .init(background: "transparent", color: "#d4af37", borderRadius: "24px", padding: "12px 24px", fontSize: nil, fontWeight: nil, border: "1px solid #d4af37", minHeight: nil)
        )
        let cards = ComponentsTokens.Cards(
            promotional: .init(background: "linear-gradient(135deg, #3d2914 0%, #1a1a1a 100%)", borderRadius: "24px", padding: "24px", position: nil, overflow: nil, minHeight: "400px", backdropFilter: nil, border: nil),
            stats: .init(background: "#2d2d2d", borderRadius: "16px", padding: "20px", position: nil, overflow: nil, minHeight: nil, backdropFilter: "blur(10px)", border: nil),
            metric: .init(background: "rgba(45, 45, 45, 0.6)", borderRadius: "12px", padding: "16px", position: nil, overflow: nil, minHeight: nil, backdropFilter: nil, border: "1px solid rgba(212, 175, 55, 0.1)")
        )
        let components = ComponentsTokens(buttons: buttons, cards: cards, charts: nil, navigation: nil, indicators: nil)
        let visual = VisualEffectsTokens(gradients: .init(primaryCard: "linear-gradient(135deg, #3d2914 0%, #1a1a1a 100%)", goldAccent: "linear-gradient(90deg, #d4af37 0%, #ffd700 100%)", overlay: "linear-gradient(180deg, transparent 0%, rgba(0,0,0,0.8) 100%)"), shadows: .init(card: "0 8px 32px rgba(0,0,0,0.4)", button: "0 4px 16px rgba(212,175,55,0.3)", subtle: "0 2px 8px rgba(0,0,0,0.2)"), animations: nil, blur: nil)
        let tokens = DesignSystemTokens(colorPalette: colors, typography: typography, layout: layout, components: components, visualEffects: visual)
        return DefaultDesignSystem(inner: JSONDesignSystem(tokens: tokens))
    }

    var palette: Palette { inner.palette }
    var typography: TypographyConfig { inner.typography }
    var spacing: SpacingScale { inner.spacing }
    var buttonTokens: ComponentsTokens.Buttons { inner.buttonTokens }
    var cardTokens: ComponentsTokens.Cards { inner.cardTokens }
    func gradientPrimaryCard() -> LinearGradient { inner.gradientPrimaryCard() }
    func gradientGoldAccent() -> LinearGradient { inner.gradientGoldAccent() }
    func gradientOverlay() -> LinearGradient { inner.gradientOverlay() }
    func shadowCard() -> (Color, CGFloat, CGFloat, CGFloat) { inner.shadowCard() }
    func shadowButton() -> (Color, CGFloat, CGFloat, CGFloat) { inner.shadowButton() }
    func shadowSubtle() -> (Color, CGFloat, CGFloat, CGFloat) { inner.shadowSubtle() }
}

// MARK: - Loader

extension JSONDesignSystem {
    static func loadFromBundle(_ bundle: Bundle = .main) -> (any DesignSystemProtocol)? {
        guard let url = bundle.url(forResource: "design", withExtension: "json") else { return nil }
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            let root = try decoder.decode(DesignTokensRoot.self, from: data)
            return JSONDesignSystem(tokens: root.designSystem)
        } catch {
            return nil
        }
    }
}

