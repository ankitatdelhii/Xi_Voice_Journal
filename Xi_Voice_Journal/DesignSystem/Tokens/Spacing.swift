import SwiftUI

struct SpacingScale {
    let xs: CGFloat
    let sm: CGFloat
    let md: CGFloat
    let lg: CGFloat
    let xl: CGFloat
    let xxl: CGFloat
}

extension SpacingScale {
    static func from(tokens: LayoutTokens.Spacing) -> SpacingScale {
        func px(_ s: String) -> CGFloat { TokenParsing.px(s) ?? 8 }
        return SpacingScale(xs: px(tokens.xs), sm: px(tokens.sm), md: px(tokens.md), lg: px(tokens.lg), xl: px(tokens.xl), xxl: px(tokens.xxl))
    }
}

