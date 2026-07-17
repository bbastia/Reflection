import SwiftUI

enum NorthCardRole {
    case standard
    case elevated
    case interactive
    case evidence
    case warning
    case learning
}

private struct NorthCardModifier: ViewModifier {
    let role: NorthCardRole
    let cornerRadius: CGFloat

    private var fill: Color {
        switch role {
        case .standard: AppColors.surface
        case .elevated: AppColors.surfaceElevated
        case .interactive: AppColors.surfaceInteractive
        case .evidence, .learning: AppColors.surfaceElevated
        case .warning: AppColors.warning.opacity(0.07)
        }
    }

    private var border: Color {
        switch role {
        case .interactive, .evidence: AppColors.accent.opacity(0.24)
        case .warning: AppColors.warning.opacity(0.28)
        case .learning: AppColors.success.opacity(0.24)
        case .standard, .elevated: AppColors.lineSoft
        }
    }

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(fill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(border, lineWidth: 1)
            )
            .shadow(
                color: role == .elevated ? Color.black.opacity(0.16) : Color.black.opacity(0.06),
                radius: role == .elevated ? 22 : 10,
                y: role == .elevated ? 8 : 4
            )
    }
}

extension View {
    func northCard(
        _ role: NorthCardRole = .standard,
        cornerRadius: CGFloat = NorthRadius.card
    ) -> some View {
        modifier(NorthCardModifier(role: role, cornerRadius: cornerRadius))
    }

    func premiumCard(elevated: Bool = false, cornerRadius: CGFloat = 22) -> some View {
        northCard(elevated ? .elevated : .standard, cornerRadius: cornerRadius)
    }

    func screenBackground() -> some View {
        self
            .background(AppColors.page.ignoresSafeArea())
    }
}
