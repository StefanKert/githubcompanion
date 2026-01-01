import SwiftUI

enum AppTheme {
    static let backgroundTop = Color(red: 0.09, green: 0.11, blue: 0.13)
    static let backgroundBottom = Color(red: 0.04, green: 0.05, blue: 0.06)
    static let panel = Color(red: 0.12, green: 0.14, blue: 0.16)
    static let panelStroke = Color.white.opacity(0.08)
    static let accent = Color(red: 0.22, green: 0.78, blue: 0.55)
    static let accentSoft = Color(red: 0.16, green: 0.25, blue: 0.22)
    static let textPrimary = Color(red: 0.94, green: 0.95, blue: 0.97)
    static let textSecondary = Color(red: 0.67, green: 0.70, blue: 0.74)
    static let shadow = Color.black.opacity(0.35)

    static let titleFont = Font.custom("Avenir Next Heavy", size: 24)
    static let headlineFont = Font.custom("Avenir Next Demi Bold", size: 14)
    static let bodyFont = Font.custom("Avenir Next", size: 12)
    static let captionFont = Font.custom("Menlo", size: 10)

    static let cornerRadius: CGFloat = 16
}

struct AppBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [AppTheme.backgroundTop, AppTheme.backgroundBottom],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(
                    RadialGradient(
                        colors: [AppTheme.accent.opacity(0.25), .clear],
                        center: .topLeading,
                        startRadius: 40,
                        endRadius: 240
                    )
                )
                .offset(x: -120, y: -140)

            RoundedRectangle(cornerRadius: 48, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.08), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 220, height: 140)
                .rotationEffect(.degrees(-12))
                .offset(x: 140, y: -60)
        }
        .ignoresSafeArea()
    }
}

struct PanelBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
                    .fill(AppTheme.panel)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
                            .stroke(AppTheme.panelStroke, lineWidth: 1)
                    )
            )
            .shadow(color: AppTheme.shadow, radius: 16, x: 0, y: 10)
    }
}

extension View {
    func panelBackground() -> some View {
        modifier(PanelBackground())
    }
}

struct CapsuleButtonStyle: ButtonStyle {
    let tint: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTheme.bodyFont)
            .foregroundStyle(AppTheme.textPrimary)
            .padding(.vertical, 8)
            .padding(.horizontal, 14)
            .background(
                Capsule()
                    .fill(tint.gradient)
            )
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(configuration.isPressed ? 0.12 : 0.2), lineWidth: 1)
            )
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct GhostButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTheme.bodyFont)
            .foregroundStyle(AppTheme.textSecondary)
            .padding(.vertical, 6)
            .padding(.horizontal, 12)
            .background(
                Capsule()
                    .fill(Color.white.opacity(configuration.isPressed ? 0.08 : 0.04))
            )
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            )
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}
