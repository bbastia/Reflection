import SwiftUI

enum NorthSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 20
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}

enum NorthRadius {
    static let control: CGFloat = 14
    static let card: CGFloat = 20
    static let elevated: CGFloat = 24
}

enum NorthMotion {
    static let quick = 0.18
    static let standard = 0.22
    static let emphasis = 0.30
}

// Shared typography helpers and small primitives that match the editorial design language.
// Use Font.system(design: .serif) so we get "New York" without bundling Instrument Serif.

extension Font {
    static func serif(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
}

extension Double {
    func clamped(to range: ClosedRange<Double> = 0...1) -> Double {
        Swift.min(Swift.max(self, range.lowerBound), range.upperBound)
    }
}

// MARK: - Eyebrow — small uppercase label above a section/value
struct Eyebrow: View {
    let text: String
    var color: Color = AppColors.accent

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 10.5, weight: .semibold))
            .tracking(1.7)
            .foregroundStyle(color)
    }
}

// MARK: - DisplayText — large serif headline
struct DisplayText: View {
    let text: String
    var size: CGFloat = 32
    var italic: Bool = false
    var color: Color = AppColors.ink

    var body: some View {
        Text(text)
            .font(.serif(size))
            .italic(italic)
            .tracking(-0.3)
            .foregroundStyle(color)
            .lineSpacing(0)
    }
}

// MARK: - Body — sans body text, ink2 by default
struct EditorialBody: View {
    let text: String
    var size: CGFloat = 13.5
    var color: Color = AppColors.ink2

    var body: some View {
        Text(text)
            .font(.system(size: size))
            .foregroundStyle(color)
            .lineSpacing(2)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - ThinBar — slim horizontal progress bar
struct ThinBar: View {
    let value: Double
    var accent: Color = AppColors.ink
    var height: CGFloat = 4
    var trackOpacity: Double = 0.08

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(AppColors.ink.opacity(trackOpacity))
                Capsule()
                    .fill(accent)
                    .frame(width: max(0, proxy.size.width * value.clamped()))
            }
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - StatusPill — rounded pill for goal status
struct StatusPill: View {
    let status: GoalStatus

    private var palette: (text: String, bg: Color, fg: Color) {
        switch status {
        case .ahead:
            return ("Ahead", AppColors.money.opacity(0.14), AppColors.money)
        case .onTrack:
            return ("On track", AppColors.mind.opacity(0.16), AppColors.mind)
        case .slightlyBehind:
            return ("Slightly behind", AppColors.growth.opacity(0.18), AppColors.growth)
        case .completed:
            return ("Completed", AppColors.ink.opacity(0.06), AppColors.ink2)
        }
    }

    var body: some View {
        Text(palette.text)
            .font(.system(size: 10.5, weight: .semibold))
            .tracking(0.4)
            .foregroundStyle(palette.fg)
            .padding(.horizontal, 9)
            .padding(.vertical, 4.5)
            .background(Capsule().fill(palette.bg))
    }
}

// MARK: - CategoryDot
struct CategoryDot: View {
    let category: GoalCategory
    var size: CGFloat = 8

    var body: some View {
        Circle()
            .fill(category.accentColor)
            .frame(width: size, height: size)
    }
}

// MARK: - CategoryIconBadge — soft rounded square with category icon
struct CategoryIconBadge: View {
    let category: GoalCategory
    var size: CGFloat = 32
    var cornerRadius: CGFloat = 10
    var iconSize: CGFloat = 16

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(category.softColor)
            .frame(width: size, height: size)
            .overlay(
                Image(systemName: category.symbol)
                    .font(.system(size: iconSize, weight: .regular))
                    .foregroundStyle(category.accentColor)
            )
    }
}

// MARK: - SerifPercent — large serif percentage with superscript %
struct SerifPercent: View {
    let value: Double
    var size: CGFloat = 22
    var color: Color = AppColors.ink

    var body: some View {
        HStack(alignment: .top, spacing: 1) {
            Text("\(Int((value.clamped() * 100).rounded()))")
                .font(.serif(size))
                .tracking(-0.25)
                .foregroundStyle(color)
            Text("%")
                .font(.serif(size * 0.45))
                .foregroundStyle(color.opacity(0.55))
                .padding(.top, size * 0.05)
        }
    }
}
