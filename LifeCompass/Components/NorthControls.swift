import SwiftUI

struct NorthSegmentedControl<Value: Hashable>: View {
    let values: [Value]
    @Binding var selection: Value
    let title: (Value) -> String

    var body: some View {
        HStack(spacing: NorthSpacing.xxs) {
            ForEach(values, id: \.self) { value in
                Button {
                    Haptics.softTap()
                    withAnimation(.easeInOut(duration: NorthMotion.quick)) {
                        selection = value
                    }
                } label: {
                    Text(title(value))
                        .font(.system(size: 12, weight: selection == value ? .semibold : .medium))
                        .foregroundStyle(selection == value ? AppColors.onAccent : AppColors.textTertiary)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(
                            Capsule()
                                .fill(selection == value ? AppColors.accent : .clear)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == value ? .isSelected : [])
            }
        }
        .padding(3)
        .background(Capsule().fill(AppColors.surfaceElevated))
        .overlay(Capsule().strokeBorder(AppColors.divider, lineWidth: 1))
    }
}

struct NorthStatusPill: View {
    let title: String
    var symbol: String? = nil
    var role: NorthSemanticRole = .neutral

    private var color: Color {
        switch role {
        case .primary: AppColors.accent
        case .success: AppColors.success
        case .warning: AppColors.warning
        case .destructive: AppColors.destructive
        case .neutral: AppColors.textSecondaryStrong
        }
    }

    var body: some View {
        HStack(spacing: NorthSpacing.xxs) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: 9, weight: .semibold))
            }
            Text(title.uppercased())
                .font(.system(size: 9.5, weight: .semibold))
                .tracking(0.8)
        }
        .foregroundStyle(color)
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(Capsule().fill(color.opacity(0.13)))
        .accessibilityElement(children: .combine)
    }
}

struct NorthIconButton: View {
    let systemImage: String
    let accessibilityLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(AppColors.textPrimary)
                .frame(width: 44, height: 44)
                .background(Circle().fill(AppColors.surfaceElevated))
                .overlay(Circle().strokeBorder(AppColors.divider, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}

struct NorthField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var axis: Axis = .horizontal

    var body: some View {
        VStack(alignment: .leading, spacing: NorthSpacing.xs) {
            Eyebrow(text: title)
            TextField(placeholder, text: $text, axis: axis)
                .font(.system(size: 15))
                .foregroundStyle(AppColors.textPrimary)
                .padding(NorthSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: NorthRadius.control, style: .continuous)
                        .fill(AppColors.textPrimary.opacity(0.035))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: NorthRadius.control, style: .continuous)
                        .strokeBorder(AppColors.divider, lineWidth: 1)
                )
        }
    }
}

struct NorthComparisonBar: View {
    let label: String
    let value: Double
    let maximum: Double
    let color: Color
    let formattedValue: String

    var body: some View {
        HStack(spacing: NorthSpacing.sm) {
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(AppColors.textTertiary)
                .frame(width: 64, alignment: .leading)
            ThinBar(value: maximum > 0 ? value / maximum : 0, accent: color, height: 8)
            Text(formattedValue)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 42, alignment: .trailing)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(formattedValue)
    }
}
