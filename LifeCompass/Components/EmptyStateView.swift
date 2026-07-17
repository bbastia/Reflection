import SwiftUI

struct EmptyStateView: View {
    let title: String
    let message: String
    var buttonTitle: String? = nil
    var systemImage = "sparkles"
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 18) {
            Circle()
                .fill(AppColors.ink.opacity(0.04))
                .frame(width: 72, height: 72)
                .overlay(
                    Image(systemName: systemImage)
                        .font(.system(size: 26, weight: .regular))
                        .foregroundStyle(AppColors.ink2)
                )

            VStack(spacing: 6) {
                Text(title)
                    .font(.serif(20))
                    .tracking(-0.1)
                    .foregroundStyle(AppColors.ink)
                    .multilineTextAlignment(.center)
                Text(message)
                    .font(.system(size: 13.5))
                    .foregroundStyle(AppColors.ink2)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let buttonTitle, let action {
                Button(action: action) {
                    Text(buttonTitle)
                        .font(.system(size: 13, weight: .semibold))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 11)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(AppColors.ink)
                        )
                        .foregroundStyle(AppColors.paperHi)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(28)
        .premiumCard()
    }
}
