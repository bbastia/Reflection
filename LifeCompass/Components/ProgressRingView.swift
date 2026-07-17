import SwiftUI

struct ProgressRingView: View {
    let progress: Double
    let size: CGFloat
    let lineWidth: CGFloat
    var accent: Color = AppColors.accent
    var title: String? = nil
    var subtitle: String? = nil
    var hero: Bool = false
    var showCenter: Bool = true

    @State private var animatedProgress = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Circle()
                .stroke(AppColors.ink.opacity(0.07), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(accent, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))

            if showCenter {
                VStack(spacing: 4) {
                    HStack(alignment: .top, spacing: 1) {
                        Text("\(Int((progress.clamped() * 100).rounded()))")
                            .font(.serif(hero ? size * 0.34 : size * 0.30))
                            .tracking(-0.5)
                            .foregroundStyle(AppColors.ink)
                        Text("%")
                            .font(.serif((hero ? size * 0.34 : size * 0.30) * 0.42))
                            .foregroundStyle(AppColors.ink.opacity(0.55))
                            .padding(.top, (hero ? size * 0.04 : size * 0.035))
                    }

                    if let title {
                        Text(title.uppercased())
                            .font(.system(size: 10, weight: .semibold))
                            .tracking(1.6)
                            .foregroundStyle(AppColors.ink3)
                            .padding(.top, 2)
                    }

                    if let subtitle {
                        Text(subtitle)
                            .font(.system(size: 10.5))
                            .foregroundStyle(AppColors.ink3)
                    }
                }
            }
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title ?? "Progress")
        .accessibilityValue("\(Int((progress.clamped() * 100).rounded())) percent")
        .onAppear {
            withAnimation(reduceMotion ? nil : .easeOut(duration: NorthMotion.emphasis)) {
                animatedProgress = progress.clamped()
            }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(reduceMotion ? nil : .easeInOut(duration: NorthMotion.standard)) {
                animatedProgress = newValue.clamped()
            }
        }
    }
}
