import SwiftUI

struct TypographyConfig {
    let familyPrimary: String
    let familySecondary: String

    let sizeHero: CGFloat
    let sizeTitle: CGFloat
    let sizeHeading: CGFloat
    let sizeBody: CGFloat
    let sizeCaption: CGFloat
    let sizeSmall: CGFloat

    let weightLight: Font.Weight
    let weightRegular: Font.Weight
    let weightMedium: Font.Weight
    let weightSemibold: Font.Weight
    let weightBold: Font.Weight
}

extension TypographyConfig {
    static func from(tokens: TypographyTokens) -> TypographyConfig {
        func px(_ s: String) -> CGFloat { TokenParsing.px(s) ?? 16 }
        func weight(_ v: Int) -> Font.Weight {
            switch v {
            case ..<350: return .light
            case 350..<450: return .regular
            case 450..<550: return .medium
            case 550..<650: return .semibold
            default: return .bold
            }
        }

        return TypographyConfig(
            familyPrimary: tokens.fontFamily.primary,
            familySecondary: tokens.fontFamily.secondary,
            sizeHero: px(tokens.sizes.hero),
            sizeTitle: px(tokens.sizes.title),
            sizeHeading: px(tokens.sizes.heading),
            sizeBody: px(tokens.sizes.body),
            sizeCaption: px(tokens.sizes.caption),
            sizeSmall: px(tokens.sizes.small),
            weightLight: weight(tokens.weights.light),
            weightRegular: weight(tokens.weights.regular),
            weightMedium: weight(tokens.weights.medium),
            weightSemibold: weight(tokens.weights.semibold),
            weightBold: weight(tokens.weights.bold)
        )
    }
}

extension Font {
    static func ds(_ size: CGFloat, weight: Font.Weight = .regular, family: String? = nil) -> Font {
        if let family, !family.isEmpty {
            return .custom(family, size: size).weight(weight)
        }
        return .system(size: size, weight: weight)
    }
}

