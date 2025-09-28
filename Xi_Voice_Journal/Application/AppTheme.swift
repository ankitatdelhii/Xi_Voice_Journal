import SwiftUI

struct DesignSystemEnvironmentKey: EnvironmentKey {
    static var defaultValue: any DesignSystemProtocol {
        JSONDesignSystem.loadFromBundle() ?? DefaultDesignSystem.fallback
    }
}

extension EnvironmentValues {
    var designSystem: any DesignSystemProtocol {
        get { self[DesignSystemEnvironmentKey.self] }
        set { self[DesignSystemEnvironmentKey.self] = newValue }
    }
}

enum AppTheme {
    static func makeDesignSystem() -> any DesignSystemProtocol {
        JSONDesignSystem.loadFromBundle() ?? DefaultDesignSystem.fallback
    }
}

