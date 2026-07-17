import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

enum NorthButtonRole {
    case primary
    case secondary
    case tertiary
    case destructive
}

struct PrimaryButton: View {
    let title: String
    var systemImage: String? = nil
    var isDisabled = false
    var role: NorthButtonRole = .primary
    let action: () -> Void

    private var foreground: Color {
        switch role {
        case .primary: AppColors.onAccent
        case .secondary, .tertiary: AppColors.textPrimary
        case .destructive: AppColors.destructive
        }
    }

    private var background: Color {
        if isDisabled { return AppColors.textPrimary.opacity(0.12) }
        return switch role {
        case .primary: AppColors.accent
        case .secondary: AppColors.surfaceElevated
        case .tertiary: Color.clear
        case .destructive: AppColors.destructive.opacity(0.10)
        }
    }

    var body: some View {
        Button(action: tap) {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 15, weight: .semibold))
                }
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .foregroundStyle(isDisabled ? AppColors.textTertiary : foreground)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(background)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(role == .secondary ? AppColors.divider : Color.clear, lineWidth: 1)
            )
            .shadow(
                color: role == .primary && !isDisabled ? AppColors.accent.opacity(0.28) : .clear,
                radius: 16,
                y: 7
            )
        }
        .disabled(isDisabled)
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isDisabled ? .isStaticText : .isButton)
    }

    private func tap() {
        Haptics.softTap()
        action()
    }
}

enum Haptics {
    static func softTap() {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        #endif
    }

    static func success() {
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }
}
