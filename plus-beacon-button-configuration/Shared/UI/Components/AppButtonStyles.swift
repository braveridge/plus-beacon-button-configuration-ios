import SwiftUI

private struct AppButtonTintKey: EnvironmentKey {
    static let defaultValue: Color = AppTheme.accent
}

extension EnvironmentValues {
    var appButtonTint: Color {
        get { self[AppButtonTintKey.self] }
        set { self[AppButtonTintKey.self] = newValue }
    }
}

extension View {
    func appButtonTint(_ color: Color) -> some View {
        environment(\.appButtonTint, color)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    var compact: Bool = false
    @Environment(\.appButtonTint) private var tintColor

    func makeBody(configuration: Configuration) -> some View {
        let resolvedTint = tintColor
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: compact ? nil : .infinity)
            .padding(.horizontal, compact ? 14 : 18)
            .padding(.vertical, 12)
            .background(resolvedTint.opacity(configuration.isPressed ? 0.85 : 1.0))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    var fullWidth: Bool = false
    @Environment(\.appButtonTint) private var tintColor

    func makeBody(configuration: Configuration) -> some View {
        let resolvedTint = tintColor
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(resolvedTint)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(resolvedTint.opacity(configuration.isPressed ? 0.08 : 0.12))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
