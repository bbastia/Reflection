import SwiftUI

struct QuickAddView: View {
    enum Selection {
        case habit
        case goal
        case checkIn
    }

    let onSelect: (Selection) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: NorthSpacing.lg) {
            header
            VStack(spacing: NorthSpacing.sm) {
                card(
                    selection: .habit,
                    title: "New habit",
                    subtitle: "Recurring with a time. Reminders optional.",
                    icon: "list.bullet.rectangle.fill",
                    accent: AppColors.mind,
                    tile: AppColors.mindSoft
                )
                card(
                    selection: .goal,
                    title: "New goal",
                    subtitle: "A longer outcome to roll up to.",
                    icon: "target",
                    accent: AppColors.health,
                    tile: AppColors.healthSoft
                )
                card(
                    selection: .checkIn,
                    title: "Quick check-in",
                    subtitle: "Log weight, savings, mood, etc.",
                    icon: "pencil.line",
                    accent: AppColors.money,
                    tile: AppColors.moneySoft
                )
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, NorthSpacing.lg)
        .padding(.top, NorthSpacing.lg)
        .padding(.bottom, NorthSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.page.ignoresSafeArea())
    }

    // MARK: - Header
    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Eyebrow(text: "Add to your day")
            (Text("What's the ") + Text("next small").italic() + Text(" step?"))
                .font(.serif(26))
                .tracking(-0.2)
                .foregroundStyle(AppColors.textPrimary)
                .lineSpacing(2)
        }
    }

    // MARK: - Card
    private func card(
        selection: Selection,
        title: String,
        subtitle: String,
        icon: String,
        accent: Color,
        tile: Color
    ) -> some View {
        Button {
            Haptics.softTap()
            onSelect(selection)
        } label: {
            HStack(spacing: NorthSpacing.sm) {
                RoundedRectangle(cornerRadius: NorthRadius.control, style: .continuous)
                    .fill(tile)
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: icon)
                            .font(.system(size: 18, weight: .regular))
                            .foregroundStyle(accent)
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(AppColors.textSecondaryStrong)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(AppColors.textTertiary)
            }
            .padding(NorthSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .northCard(.interactive)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens \(title.lowercased())")
    }
}
