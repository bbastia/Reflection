import SwiftUI

struct NorthAppBar<Trailing: View>: View {
    let eyebrow: String?
    let title: String
    @ViewBuilder let trailing: () -> Trailing

    init(
        eyebrow: String? = nil,
        title: String,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) {
        self.eyebrow = eyebrow
        self.title = title
        self.trailing = trailing
    }

    var body: some View {
        HStack(alignment: .center, spacing: NorthSpacing.sm) {
            VStack(alignment: .leading, spacing: 2) {
                if let eyebrow { Eyebrow(text: eyebrow) }
                Text(title)
                    .font(.serif(28))
                    .tracking(-0.25)
                    .foregroundStyle(AppColors.textPrimary)
            }
            Spacer(minLength: NorthSpacing.sm)
            trailing()
        }
        .padding(.horizontal, NorthSpacing.lg)
        .padding(.top, NorthSpacing.xs)
    }
}

extension NorthAppBar where Trailing == EmptyView {
    init(eyebrow: String? = nil, title: String) {
        self.init(eyebrow: eyebrow, title: title) { EmptyView() }
    }
}

struct NorthPageHeader: View {
    let eyebrow: String
    let title: AttributedString
    var detail: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: NorthSpacing.xs) {
            Eyebrow(text: eyebrow)
            Text(title)
                .font(.serif(30))
                .tracking(-0.3)
                .foregroundStyle(AppColors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            if let detail {
                EditorialBody(text: detail, size: 13)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct NorthSectionHeader: View {
    let title: String
    var detail: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)
            Spacer()
            if let detail {
                Text(detail)
                    .font(.system(size: 11))
                    .foregroundStyle(AppColors.textTertiary)
            }
        }
    }
}

struct NorthStateCard: View {
    let eyebrow: String
    let title: String
    let detail: String
    var symbol: String = "sparkles"
    var role: NorthCardRole = .standard

    var body: some View {
        HStack(alignment: .top, spacing: NorthSpacing.sm) {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppColors.accent)
                .frame(width: 34, height: 34)
                .background(Circle().fill(AppColors.accentSoft))
            VStack(alignment: .leading, spacing: NorthSpacing.xs) {
                Eyebrow(text: eyebrow)
                Text(title)
                    .font(.serif(19))
                    .foregroundStyle(AppColors.textPrimary)
                EditorialBody(text: detail, size: 12.5)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(NorthSpacing.md)
        .northCard(role)
        .accessibilityElement(children: .combine)
    }
}
