import SwiftUI

// Compact goal row used in the Goals list and similar surfaces.
// (The "feature" goal card lives inline in GoalsView for tighter layout control.)
struct GoalCardView: View {
    let goal: Goal
    let snapshot: ProgressSnapshot

    var body: some View {
        HStack(spacing: 14) {
            CategoryIconBadge(category: goal.category, size: 44, cornerRadius: 14, iconSize: 18)

            VStack(alignment: .leading, spacing: 6) {
                Text(goal.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)

                Text("\(goal.resolvedLevel.title) · \(valueText(goal.currentValue, unit: goal.unit))/\(valueText(goal.targetValue, unit: goal.unit))")
                    .font(.system(size: 11))
                    .foregroundStyle(AppColors.textTertiary)
                    .lineLimit(1)

                ThinBar(value: snapshot.outcomeProgress, accent: goal.category.accentColor, height: 3)
                    .padding(.top, 2)
            }

            VStack(alignment: .trailing, spacing: 6) {
                SerifPercent(value: snapshot.outcomeProgress, size: 18)
                StatusPill(status: snapshot.status)
            }
            .frame(minWidth: 90, alignment: .trailing)
        }
        .padding(14)
        .northCard(.interactive)
        .accessibilityElement(children: .combine)
        .accessibilityValue("\(Int((snapshot.outcomeProgress * 100).rounded())) percent, \(snapshot.status.title)")
    }

    private func valueText(_ value: Double, unit: String) -> String {
        if unit == "₹" || unit == "$" || unit == "€" {
            let formatted = value.formatted(.number.precision(.fractionLength(0)))
            return "\(unit)\(formatted)"
        }
        if unit.isEmpty {
            return value.formatted(.number.precision(.fractionLength(0...1)))
        }
        return "\(value.formatted(.number.precision(.fractionLength(0...1)))) \(unit)"
    }
}
