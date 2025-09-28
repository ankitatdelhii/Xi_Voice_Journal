import Foundation
import SwiftUI

// Root JSON model for design.json
struct DesignTokensRoot: Codable {
    let designSystem: DesignSystemTokens
}

struct DesignSystemTokens: Codable {
    let colorPalette: ColorPaletteTokens
    let typography: TypographyTokens
    let layout: LayoutTokens
    let components: ComponentsTokens
    let visualEffects: VisualEffectsTokens
}

// MARK: - Colors

struct ColorPaletteTokens: Codable {
    let primary: PrimaryColors
    let accent: AccentColors
    let text: TextColors
    let background: BackgroundColors

    struct PrimaryColors: Codable { let dark: String; let darkGray: String; let mediumGray: String; let lightGray: String }
    struct AccentColors: Codable { let gold: String; let brightGold: String; let warmGold: String }
    struct TextColors: Codable { let primary: String; let secondary: String; let tertiary: String; let accent: String }
    struct BackgroundColors: Codable { let primary: String; let secondary: String; let card: String; let overlay: String }
}

// MARK: - Typography

struct TypographyTokens: Codable {
    let fontFamily: FontFamily
    let sizes: FontSizes
    let weights: FontWeights

    struct FontFamily: Codable { let primary: String; let secondary: String }
    struct FontSizes: Codable { let hero: String; let title: String; let heading: String; let body: String; let caption: String; let small: String }
    struct FontWeights: Codable { let light: Int; let regular: Int; let medium: Int; let semibold: Int; let bold: Int }
}

// MARK: - Layout

struct LayoutTokens: Codable {
    let spacing: Spacing
    struct Spacing: Codable { let xs: String; let sm: String; let md: String; let lg: String; let xl: String; let xxl: String }
}

// MARK: - Components

struct ComponentsTokens: Codable {
    let buttons: Buttons
    let cards: Cards
    let charts: Charts?
    let navigation: Navigation?
    let indicators: Indicators?

    struct Buttons: Codable { let primary: ButtonStyleTokens; let secondary: ButtonStyleTokens }
    struct ButtonStyleTokens: Codable {
        let background: String?
        let color: String?
        let borderRadius: String?
        let padding: String?
        let fontSize: String?
        let fontWeight: Int?
        let border: String?
        let minHeight: String?
    }

    struct Cards: Codable {
        let promotional: CardStyleTokens
        let stats: CardStyleTokens
        let metric: CardStyleTokens
    }
    struct CardStyleTokens: Codable {
        let background: String?
        let borderRadius: String?
        let padding: String?
        let position: String?
        let overflow: String?
        let minHeight: String?
        let backdropFilter: String?
        let border: String?
    }

    struct Charts: Codable { let lineChart: LineChart?; let barChart: BarChart? }
    struct LineChart: Codable { let strokeColor: String?; let strokeWidth: String?; let gridColor: String?; let backgroundColor: String?; let height: String? }
    struct BarChart: Codable { let barColor: String?; let backgroundColor: String?; let spacing: String?; let borderRadius: String? }

    struct Navigation: Codable { let header: Header?; let backButton: BackButton? }
    struct Header: Codable { let height: String?; let padding: String?; let background: String? }
    struct BackButton: Codable { let size: String?; let color: String?; let background: String? }

    struct Indicators: Codable { let pagination: Pagination?; let progress: Progress? }
    struct Pagination: Codable { let dotSize: String?; let activeColor: String?; let inactiveColor: String?; let spacing: String? }
    struct Progress: Codable { let height: String?; let backgroundColor: String?; let fillColor: String?; let borderRadius: String? }
}

// MARK: - Visual Effects

struct VisualEffectsTokens: Codable {
    let gradients: Gradients
    let shadows: Shadows
    let animations: Animations?
    let blur: Blur?

    struct Gradients: Codable { let primaryCard: String; let goldAccent: String; let overlay: String }
    struct Shadows: Codable { let card: String; let button: String; let subtle: String }
    struct Animations: Codable { let fadeIn: String?; let slideUp: String?; let scaleHover: String? }
    struct Blur: Codable { let backdrop: String?; let subtle: String? }
}

// MARK: - Utilities

enum TokenParsing {
    /// Converts strings like "16px" to CGFloat (returns nil if cannot parse)
    static func px(_ value: String?) -> CGFloat? {
        guard let v = value?.trimmingCharacters(in: .whitespacesAndNewlines) else { return nil }
        if v.hasSuffix("px"), let number = Double(v.dropLast(2)) { return CGFloat(number) }
        return Double(v).map { CGFloat($0) }
    }

    /// Extract first color (hex or rgba) from a style string
    static func firstColor(from string: String?) -> Color? {
        guard let s = string else { return nil }
        if let hex = CSSParsing.hexColors(in: s).first, let color = try? Color(hex: hex) { return color }
        if s.lowercased().contains("rgba(") || s.lowercased().contains("rgb(") { return try? Color(rgbaString: s) }
        if s.trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("#") { return try? Color(hex: s) }
        return nil
    }

    /// Very small CSS-like linear-gradient parser: extracts the first two hex colors.
    static func gradientColors(from string: String?, fallback1: Color, fallback2: Color) -> [Color] {
        guard let s = string else { return [fallback1, fallback2] }
        let hexes = CSSParsing.hexColors(in: s)
        if hexes.count >= 2 {
            let c1 = (try? Color(hex: hexes[0])) ?? fallback1
            let c2 = (try? Color(hex: hexes[1])) ?? fallback2
            return [c1, c2]
        }
        // try single explicit rgba
        if let c = firstColor(from: s) { return [c, fallback2] }
        return [fallback1, fallback2]
    }
}

