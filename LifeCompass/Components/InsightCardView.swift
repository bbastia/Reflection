import SwiftUI

struct InsightCardView: View {
    let text: String
    var symbol: String = "sparkles"
    var accent: Color = AppColors.mind
    var eyebrow: String = "Gentle insight"

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(accent.opacity(0.14))
                .frame(width: 34, height: 34)
                .overlay(
                    Image(systemName: symbol)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(accent)
                )

            VStack(alignment: .leading, spacing: 6) {
                Eyebrow(text: eyebrow, color: accent)
                Text(text)
                    .font(.serif(17))
                    .tracking(-0.1)
                    .foregroundStyle(AppColors.textPrimary)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(20)
        .northCard(.learning)
        .accessibilityElement(children: .combine)
    }
}
