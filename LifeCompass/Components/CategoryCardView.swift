import SwiftUI

struct CategoryCardView: View {
    let category: GoalCategory
    let progress: Double
    var subtitle: String = "Active goals"

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 6) {
                CategoryDot(category: category)
                Eyebrow(text: category.title, color: category.accentColor)
                Spacer(minLength: 0)
            }

            SerifPercent(value: progress, size: 22)

            ThinBar(value: progress, accent: category.accentColor, height: 3)

            Text(subtitle)
                .font(.system(size: 10.5))
                .foregroundStyle(AppColors.textTertiary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .northCard(.standard, cornerRadius: NorthRadius.control)
        .accessibilityElement(children: .combine)
        .accessibilityValue("\(Int((progress * 100).rounded())) percent, \(subtitle)")
    }
}
