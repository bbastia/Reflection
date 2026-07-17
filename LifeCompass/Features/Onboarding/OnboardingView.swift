import SwiftUI

struct OnboardingView: View {
    let onComplete: () -> Void

    @State private var page = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            eyebrow: "01 · Direction",
            title: "Set goals that ",
            italic: "actually move",
            suffix: " your life.",
            body: "Choose meaningful goals across health, money, mind, growth, and relationships."
        ),
        OnboardingPage(
            eyebrow: "02 · Daily action",
            title: "Track the small ",
            italic: "choices",
            suffix: " that matter.",
            body: "Log a walk, a savings note, or a mood check — without turning your day into a checklist."
        ),
        OnboardingPage(
            eyebrow: "03 · Private intelligence",
            title: "Find a pattern, then ",
            italic: "test it gently",
            suffix: ".",
            body: "Compass Loop uses typed, dated records to suggest a small experiment. Evidence stays local until you explicitly approve what is shared."
        )
    ]

    var body: some View {
        VStack(spacing: 0) {
            brandRow

            compassIllustration
                .padding(.top, 30)
                .padding(.bottom, 24)

            titleBlock
                .padding(.horizontal, 22)

            Spacer(minLength: 18)

            dotsAndButton
                .padding(.horizontal, 22)
                .padding(.bottom, 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .screenBackground()
    }

    // MARK: - Brand
    private var brandRow: some View {
        HStack {
            HStack(spacing: 8) {
                compassMark
                Text(AppBrand.name)
                    .font(.serif(18))
                    .foregroundStyle(AppColors.ink)
            }
            Spacer()
            Button {
                onComplete()
            } label: {
                Text("Skip")
                    .font(.system(size: 12))
                    .foregroundStyle(AppColors.ink3)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 22)
        .padding(.top, 12)
    }

    private var compassMark: some View {
        ZStack {
            Circle()
                .stroke(AppColors.ink, lineWidth: 1.5)
                .frame(width: 24, height: 24)
            Image(systemName: "location.north.fill")
                .font(.system(size: 10))
                .foregroundStyle(AppColors.accent)
        }
    }

    // MARK: - Compass illustration
    private var compassIllustration: some View {
        ZStack {
            // Outer ring with gradient
            Circle()
                .stroke(AppColors.ink.opacity(0.08), lineWidth: 1.2)
                .frame(width: 250, height: 250)

            Circle()
                .trim(from: 0, to: 0.825)
                .stroke(
                    AngularGradient(
                        colors: [AppColors.accent, AppColors.growth, AppColors.mind, AppColors.accent],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: 250, height: 250)

            // Compass needle
            CompassNeedle()
                .frame(width: 220, height: 220)

            // Center
            Circle()
                .fill(AppColors.paperHi)
                .frame(width: 14, height: 14)
                .overlay(
                    Circle().strokeBorder(AppColors.ink, lineWidth: 1.5)
                )
            Circle()
                .fill(AppColors.accent)
                .frame(width: 4, height: 4)

            // Category dots at compass points
            VStack {
                Circle().fill(AppColors.health).frame(width: 10, height: 10)
                Spacer()
                Circle().fill(AppColors.mind).frame(width: 10, height: 10)
            }
            .frame(height: 250)

            HStack {
                Circle().fill(AppColors.money).frame(width: 10, height: 10)
                Spacer()
                Circle().fill(AppColors.growth).frame(width: 10, height: 10)
            }
            .frame(width: 250)
        }
        .frame(width: 280, height: 280)
    }

    // MARK: - Title block
    private var titleBlock: some View {
        let current = pages[page]
        return VStack(spacing: 14) {
            Eyebrow(text: current.eyebrow)

            (Text(current.title) + Text(current.italic).italic() + Text(current.suffix))
                .font(.serif(30))
                .tracking(-0.3)
                .multilineTextAlignment(.center)
                .foregroundStyle(AppColors.ink)
                .lineSpacing(2)

            EditorialBody(text: current.body, size: 14)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
        }
    }

    // MARK: - Dots + button
    private var dotsAndButton: some View {
        VStack(spacing: 14) {
            HStack(spacing: 8) {
                ForEach(0..<pages.count, id: \.self) { i in
                    Capsule()
                        .fill(i == page ? AppColors.accent : AppColors.textPrimary.opacity(0.18))
                        .frame(width: i == page ? 22 : 6, height: 6)
                        .animation(.easeInOut(duration: 0.2), value: page)
                }
            }

            PrimaryButton(
                title: page == pages.count - 1 ? "Get started" : "Continue",
                systemImage: page == pages.count - 1 ? "arrow.right" : "chevron.right"
            ) {
                if page == pages.count - 1 {
                    onComplete()
                } else {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        page += 1
                    }
                }
            }

            if page == pages.count - 1 {
                Text("")
                    .font(.system(size: 12))
                    .foregroundStyle(AppColors.ink3)
            } else {
                HStack(spacing: 4) {
                    Text("Already use \(AppBrand.name)?")
                        .font(.system(size: 12))
                        .foregroundStyle(AppColors.ink3)
                    Button("Sign in") {}
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(AppColors.ink)
                        .buttonStyle(.plain)
                }
                .padding(.top, 2)
            }
        }
    }
}

private struct OnboardingPage {
    let eyebrow: String
    let title: String
    let italic: String
    let suffix: String
    let body: String
}

private struct CompassNeedle: View {
    var body: some View {
        GeometryReader { proxy in
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
            let topY = proxy.size.height * 0.08
            let bottomY = proxy.size.height * 0.92
            let leftX = proxy.size.width * 0.45
            let rightX = proxy.size.width * 0.55

            ZStack {
                // Top half (health terracotta)
                Path { path in
                    path.move(to: CGPoint(x: center.x, y: topY))
                    path.addLine(to: CGPoint(x: rightX, y: center.y))
                    path.addLine(to: CGPoint(x: center.x, y: center.y))
                    path.closeSubpath()
                }
                .fill(AppColors.accent)

                Path { path in
                    path.move(to: CGPoint(x: center.x, y: topY))
                    path.addLine(to: CGPoint(x: leftX, y: center.y))
                    path.addLine(to: CGPoint(x: center.x, y: center.y))
                    path.closeSubpath()
                }
                .fill(AppColors.ink.opacity(0.08))

                // Bottom half (ink)
                Path { path in
                    path.move(to: CGPoint(x: center.x, y: bottomY))
                    path.addLine(to: CGPoint(x: leftX, y: center.y))
                    path.addLine(to: CGPoint(x: center.x, y: center.y))
                    path.closeSubpath()
                }
                .fill(AppColors.ink)

                Path { path in
                    path.move(to: CGPoint(x: center.x, y: bottomY))
                    path.addLine(to: CGPoint(x: rightX, y: center.y))
                    path.addLine(to: CGPoint(x: center.x, y: center.y))
                    path.closeSubpath()
                }
                .fill(AppColors.ink.opacity(0.08))
            }
        }
    }
}
