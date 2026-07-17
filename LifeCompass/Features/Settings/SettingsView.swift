import SwiftData
import SwiftUI
import UserNotifications

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @AppStorage("sampleDataEnabled") private var sampleDataEnabled = true
    @AppStorage("currencyPreference") private var currencyPreference = "₹"
    @AppStorage("weightUnitPreference") private var weightUnitPreference = "kg"
    @AppStorage("appTheme") private var appTheme = AppTheme.system.rawValue
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = true
    @AppStorage("judgeDemoEnabled") private var judgeDemoEnabled = false

    @State private var showResetAlert = false
    @State private var showJudgeDemoAlert = false
    @State private var resetErrorMessage: String?
    @State private var notificationAuthStatus: UNAuthorizationStatus = .notDetermined

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                appBar
                profileCard
                judgeDemoSection
                dailyTrackerSection
                appearanceSection
                preferencesSection
                intelligenceSection
                privacySection
                dataSection
                footer
            }
            .padding(.bottom, 30)
        }
        .scrollIndicators(.hidden)
        .navigationBarHidden(true)
        .screenBackground()
        .alert("Reset \(AppBrand.name) data?", isPresented: $showResetAlert) {
            Button("Reset", role: .destructive) {
                do {
                    try SampleDataService.resetAllData(in: modelContext)
                    judgeDemoEnabled = false
                    if sampleDataEnabled {
                        SampleDataService.seedIfNeeded(in: modelContext)
                    }
                } catch {
                    resetErrorMessage = "Your data was not changed. Please try again."
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This clears local goals, logs, actions, and reflections on this device.")
        }
        .alert("Load the Judge Demo story?", isPresented: $showJudgeDemoAlert) {
            Button(judgeDemoEnabled ? "Reload Demo" : "Load Demo", role: .destructive) {
                loadJudgeDemo()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This replaces local data with a 21-day story that is ready for the real Compass generation flow. No AI answer is preloaded.")
        }
        .alert(
            "Couldn’t update data",
            isPresented: Binding(
                get: { resetErrorMessage != nil },
                set: { isPresented in
                    if !isPresented {
                        resetErrorMessage = nil
                    }
                }
            )
        ) {
            Button("OK", role: .cancel) {
                resetErrorMessage = nil
            }
        } message: {
            Text(resetErrorMessage ?? "Your data was not changed.")
        }
        .task {
            notificationAuthStatus = await NotificationService.authorizationStatus()
        }
    }

    // MARK: - Daily tracker
    private var dailyTrackerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Daily tracker")
                .padding(.leading, 4)

            VStack(spacing: 0) {
                NavigationLink {
                    HabitsListView()
                } label: {
                    HStack(spacing: 14) {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(AppColors.mindSoft)
                            .frame(width: 32, height: 32)
                            .overlay(
                                Image(systemName: "list.bullet.rectangle")
                                    .font(.system(size: 14))
                                    .foregroundStyle(AppColors.mind)
                            )
                        Text("Habits")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(AppColors.ink)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11))
                            .foregroundStyle(AppColors.ink3)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.plain)

                divider

                Button {
                    openNotificationSettings()
                } label: {
                    HStack(spacing: 14) {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(AppColors.healthSoft)
                            .frame(width: 32, height: 32)
                            .overlay(
                                Image(systemName: "bell.fill")
                                    .font(.system(size: 14))
                                    .foregroundStyle(AppColors.health)
                            )
                        Text("Reminders")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(AppColors.ink)
                        Spacer()
                        notificationStatusPill
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11))
                            .foregroundStyle(AppColors.ink3)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.plain)
            }
            .premiumCard()
        }
        .padding(.horizontal, 18)
    }

    private var notificationStatusPill: some View {
        let palette: (text: String, bg: Color, fg: Color)
        switch notificationAuthStatus {
        case .authorized, .provisional, .ephemeral:
            palette = ("Allowed", AppColors.mind.opacity(0.14), AppColors.mind)
        case .denied:
            palette = ("Off", AppColors.health.opacity(0.14), AppColors.health)
        case .notDetermined:
            palette = ("Not set", AppColors.ink.opacity(0.06), AppColors.ink2)
        @unknown default:
            palette = ("Unknown", AppColors.ink.opacity(0.06), AppColors.ink2)
        }
        return Text(palette.text)
            .font(.system(size: 10.5, weight: .semibold))
            .tracking(0.4)
            .foregroundStyle(palette.fg)
            .padding(.horizontal, 9)
            .padding(.vertical, 4.5)
            .background(Capsule().fill(palette.bg))
    }

    private func openNotificationSettings() {
        Haptics.softTap()
        #if canImport(UIKit)
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
        #endif
    }

    // MARK: - AppBar
    private var appBar: some View {
        HStack(alignment: .center, spacing: 12) {
            Button {
                Haptics.softTap()
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17))
                    .foregroundStyle(AppColors.ink)
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)

            VStack(spacing: 2) {
                Eyebrow(text: "Account")
                Text("Settings")
                    .font(.serif(20))
                    .tracking(-0.1)
                    .foregroundStyle(AppColors.ink)
            }
            .frame(maxWidth: .infinity)

            Spacer().frame(width: 32)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }

    // MARK: - Profile
    private var profileCard: some View {
        HStack(spacing: 14) {
            Circle()
                .fill(LinearGradient(
                    colors: [AppColors.healthSoft, AppColors.mindSoft],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
                .frame(width: 56, height: 56)
                .overlay(
                    Text("Aa")
                        .font(.serif(22))
                        .foregroundStyle(AppColors.ink)
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(AppBrand.name)
                    .font(.serif(20))
                    .tracking(-0.1)
                    .foregroundStyle(AppColors.ink)
                Text("Your tracking data stays on this device unless you choose Generate Compass. You review the summary before it is sent.")
                    .font(.system(size: 12))
                    .foregroundStyle(AppColors.ink2)
            }
            Spacer(minLength: 0)
        }
        .padding(18)
        .premiumCard(elevated: true)
        .padding(.horizontal, 18)
    }

    // MARK: - Appearance
    private var appearanceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Appearance")
                .padding(.leading, 4)

            HStack(spacing: 10) {
                ForEach(AppTheme.allCases) { theme in
                    themeCard(theme)
                }
            }
        }
        .padding(.horizontal, 18)
    }

    private func themeCard(_ theme: AppTheme) -> some View {
        let isActive = appTheme == theme.rawValue
        return Button {
            Haptics.softTap()
            appTheme = theme.rawValue
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(themePreviewBackground(theme))
                        .frame(height: 60)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(AppColors.line, lineWidth: 1)
                        )
                    VStack(spacing: 4) {
                        Capsule()
                            .fill(theme == .dark ? Color.white.opacity(0.7) : AppColors.ink3)
                            .frame(width: 24, height: 4)
                        Capsule()
                            .fill(theme == .dark ? Color.white.opacity(0.35) : AppColors.ink.opacity(0.18))
                            .frame(width: 38, height: 4)
                    }
                    .offset(x: -16, y: -8)
                }
                HStack {
                    Text(theme.title)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(AppColors.ink)
                    Spacer()
                    if isActive {
                        Circle()
                            .fill(AppColors.ink)
                            .frame(width: 16, height: 16)
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(AppColors.paperHi)
                            )
                    }
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(AppColors.paper)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(isActive ? AppColors.ink : AppColors.lineSoft, lineWidth: isActive ? 1.5 : 1)
            )
        }
        .buttonStyle(.plain)
    }

    private func themePreviewBackground(_ theme: AppTheme) -> AnyShapeStyle {
        switch theme {
        case .system:
            return AnyShapeStyle(LinearGradient(colors: [AppColors.bg, Color(red: 0.16, green: 0.14, blue: 0.13)],
                                               startPoint: .leading, endPoint: .trailing))
        case .light: return AnyShapeStyle(AppColors.bg)
        case .dark: return AnyShapeStyle(Color(red: 0.11, green: 0.09, blue: 0.08))
        }
    }

    // MARK: - Preferences
    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Preferences")
                .padding(.leading, 4)

            VStack(spacing: 0) {
                preferenceRow(icon: "indianrupeesign.circle", title: "Currency", value: currencyPreference, options: ["₹", "$", "€"]) { newValue in
                    currencyPreference = newValue
                }
                divider
                preferenceRow(icon: "scalemass", title: "Weight unit", value: weightUnitPreference, options: ["kg", "lb"]) { newValue in
                    weightUnitPreference = newValue
                }
            }
            .premiumCard()
        }
        .padding(.horizontal, 18)
    }

    private func preferenceRow(icon: String, title: String, value: String, options: [String], onSelect: @escaping (String) -> Void) -> some View {
        Menu {
            ForEach(options, id: \.self) { option in
                Button(option) { onSelect(option) }
            }
        } label: {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(AppColors.ink.opacity(0.04))
                    .frame(width: 32, height: 32)
                    .overlay(
                        Image(systemName: icon)
                            .font(.system(size: 14))
                            .foregroundStyle(AppColors.ink2)
                    )
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(AppColors.ink)
                Spacer()
                Text(value)
                    .font(.system(size: 12.5))
                    .foregroundStyle(AppColors.ink3)
                Image(systemName: "chevron.right")
                    .font(.system(size: 11))
                    .foregroundStyle(AppColors.ink3)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
    }

    private var divider: some View {
        Rectangle()
            .fill(AppColors.lineSoft)
            .frame(height: 1)
            .padding(.horizontal, 18)
    }

    // MARK: - Intelligence
    private var intelligenceSection: some View {
        let isBackendConfigured = AIBackendConfiguration.endpoint(
            from: Bundle.main.infoDictionary ?? [:]
        ) != nil

        return VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Intelligence")
                .padding(.leading, 4)

            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(LinearGradient(
                            colors: [AppColors.mindSoft, AppColors.healthSoft],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                        .frame(width: 36, height: 36)
                        .overlay(
                            Image(systemName: "sparkles")
                                .font(.system(size: 14))
                                .foregroundStyle(AppColors.ink)
                        )

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Compass AI")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(AppColors.ink)
                        Text(isBackendConfigured ? "Secure backend configured" : "Backend not configured")
                            .font(.system(size: 11))
                            .foregroundStyle(AppColors.ink2)
                    }

                    Spacer()

                    HStack(spacing: 6) {
                        Circle()
                            .fill(isBackendConfigured ? AppColors.money : AppColors.ink.opacity(0.18))
                            .frame(width: 8, height: 8)
                        Text(isBackendConfigured ? "Ready" : "Off")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(AppColors.ink2)
                    }
                }

                Text("AI requests use the configured HTTPS backend. This app does not embed a provider API key.")
                    .font(.system(size: 11.5))
                    .foregroundStyle(AppColors.ink2)
                    .lineSpacing(2)
            }
            .padding(18)
            .premiumCard()
        }
        .padding(.horizontal, 18)
    }

    // MARK: - Judge demo
    private var judgeDemoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Submission preview")
                .padding(.leading, 4)

            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 12) {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(LinearGradient(
                            colors: [AppColors.accentSoft, AppColors.mindSoft],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 42, height: 42)
                        .overlay(
                            Image(systemName: "sparkles.rectangle.stack")
                                .font(.system(size: 17, weight: .medium))
                                .foregroundStyle(AppColors.accent)
                        )

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text("Judge Demo")
                                .font(.serif(19))
                                .foregroundStyle(AppColors.ink)
                            if judgeDemoEnabled {
                                NorthStatusPill(title: "Ready", symbol: "checkmark", role: .success)
                            }
                        }
                        Text("A 21-day story with enough evidence to demonstrate the complete Compass Loop.")
                            .font(.system(size: 11.5))
                            .foregroundStyle(AppColors.ink2)
                            .lineSpacing(2)
                    }
                }

                HStack(spacing: 8) {
                    demoFeature("21 days", symbol: "calendar")
                    demoFeature("Evidence ready", symbol: "chart.xyaxis.line")
                    demoFeature("Live AI", symbol: "sparkles")
                }

                Button {
                    Haptics.softTap()
                    showJudgeDemoAlert = true
                } label: {
                    HStack {
                        Text(judgeDemoEnabled ? "Reload demo story" : "Load demo story")
                            .font(.system(size: 13, weight: .semibold))
                        Spacer()
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(AppColors.paperHi)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(AppColors.accent)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityHint("Replaces local data after confirmation")

                Text("Loading the story never sends data. The evidence screen still requires explicit approval before contacting the secure backend.")
                    .font(.system(size: 10.5))
                    .foregroundStyle(AppColors.ink3)
                    .lineSpacing(2)
            }
            .padding(18)
            .premiumCard(elevated: true)
        }
        .padding(.horizontal, 18)
    }

    private func demoFeature(_ title: String, symbol: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: symbol)
                .font(.system(size: 9, weight: .semibold))
            Text(title)
                .font(.system(size: 10.5, weight: .semibold))
                .lineLimit(1)
        }
        .foregroundStyle(AppColors.ink2)
        .padding(.horizontal, 9)
        .padding(.vertical, 6)
        .background(Capsule().fill(AppColors.ink.opacity(0.045)))
        .accessibilityElement(children: .combine)
    }

    private func loadJudgeDemo() {
        do {
            try SampleDataService.loadJudgeDemo(in: modelContext)
            sampleDataEnabled = true
            judgeDemoEnabled = true
            Haptics.success()
        } catch {
            resetErrorMessage = "The demo story could not be loaded. Your data was not changed."
        }
    }

    // MARK: - Privacy and support
    private var privacySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Privacy & support")
                .padding(.leading, 4)

            VStack(spacing: 0) {
                Link(destination: AppLinks.privacyPolicy) {
                    externalLinkRow(
                        symbol: "hand.raised.fill",
                        title: "Privacy policy",
                        detail: "What stays private and what AI receives",
                        tint: AppColors.mind
                    )
                }

                divider

                Link(destination: AppLinks.support) {
                    externalLinkRow(
                        symbol: "questionmark.bubble.fill",
                        title: "Help & support",
                        detail: "Troubleshooting and contact",
                        tint: AppColors.accent
                    )
                }
            }
            .premiumCard()
        }
        .padding(.horizontal, 18)
    }

    private func externalLinkRow(
        symbol: String,
        title: String,
        detail: String,
        tint: Color
    ) -> some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(tint.opacity(0.12))
                .frame(width: 34, height: 34)
                .overlay(
                    Image(systemName: symbol)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(tint)
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(AppColors.ink)
                Text(detail)
                    .font(.system(size: 10.5))
                    .foregroundStyle(AppColors.ink3)
            }

            Spacer(minLength: 8)

            Image(systemName: "arrow.up.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(AppColors.ink3)
        }
        .padding(.horizontal, 18)
        .frame(minHeight: 58)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens in your browser")
    }

    // MARK: - Data
    private var dataSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Data")
                .padding(.leading, 4)

            VStack(spacing: 0) {
                HStack(spacing: 14) {
                    Text("Sample data")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(AppColors.ink)
                    Spacer()
                    Toggle("", isOn: $sampleDataEnabled)
                        .labelsHidden()
                        .tint(AppColors.ink)
                        .onChange(of: sampleDataEnabled) { _, isEnabled in
                            if isEnabled {
                                SampleDataService.seedIfNeeded(in: modelContext)
                            }
                        }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)

                divider

                Button {
                    showResetAlert = true
                } label: {
                    HStack {
                        Text("Reset local data")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(AppColors.health)
                        Spacer()
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.plain)

                divider

                Button {
                    hasCompletedOnboarding = false
                } label: {
                    HStack {
                        Text("Show onboarding again")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(AppColors.ink)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11))
                            .foregroundStyle(AppColors.ink3)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.plain)
            }
            .premiumCard()
        }
        .padding(.horizontal, 18)
    }

    // MARK: - Footer
    private var footer: some View {
        VStack(spacing: 4) {
            Text(AppBrand.name)
                .font(.serif(16))
                .italic()
                .foregroundStyle(AppColors.ink2)
            Text("v\(releaseVersion) · Small daily progress.")
                .font(.system(size: 11))
                .foregroundStyle(AppColors.ink3)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
    }

    private var releaseVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
            ?? "1.0"
    }
}
