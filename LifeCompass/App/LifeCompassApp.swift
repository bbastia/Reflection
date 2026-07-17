import SwiftData
import SwiftUI

@main
struct LifeCompassApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("appTheme") private var appTheme = AppTheme.system.rawValue
    @AppStorage("sampleDataEnabled") private var sampleDataEnabled = true

    var body: some Scene {
        WindowGroup {
            RootView(
                hasCompletedOnboarding: $hasCompletedOnboarding,
                sampleDataEnabled: sampleDataEnabled
            )
            // Pass nil for .system so SwiftUI follows the device setting —
            // dark phone → Midnight, light phone → Paper, automatically.
            .preferredColorScheme(AppTheme(rawValue: appTheme)?.colorScheme)
            .tint(AppColors.accent)
        }
        .modelContainer(for: [
            Goal.self,
            DailyLog.self,
            DailyAction.self,
            Reflection.self,
            Habit.self,
            HabitCompletion.self,
            GeneratedCompass.self,
            CompassExperiment.self,
            CompassLearning.self
        ])
    }
}

struct RootView: View {
    @Environment(\.modelContext) private var modelContext

    @Binding var hasCompletedOnboarding: Bool
    let sampleDataEnabled: Bool

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingView {
                    hasCompletedOnboarding = true
                }
            }
        }
        .task {
            HabitNotificationDelegate.shared.register()
        }
        .task(id: hasCompletedOnboarding) {
            guard hasCompletedOnboarding, sampleDataEnabled else { return }
            SampleDataService.seedIfNeeded(in: modelContext)
        }
    }
}

enum QuickAddFlow: Identifiable {
    case menu, habit, goal, checkIn
    var id: Self { self }
}

struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var activeTab: Tab = .today
    @State private var presentedFlow: QuickAddFlow?

    enum Tab: String, CaseIterable, Identifiable {
        case today, goals, reflect, insights
        var id: String { rawValue }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            currentTab
                // Floating tab bar is ~64pt tall, sits 8pt from the bottom,
                // and the FAB protrudes ~22pt above it (~96pt total). Reserve
                // 110pt so the last row of content (Quick check-in tiles)
                // always clears the bar, even on phones with no home indicator.
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    Color.clear.frame(height: 110)
                }

            FloatingTabBar(
                active: $activeTab,
                onAdd: {
                    Haptics.softTap()
                    presentedFlow = .menu
                }
            )
            .padding(.horizontal, NorthSpacing.sm)
            .padding(.bottom, NorthSpacing.xs)
        }
        .background(AppColors.page.ignoresSafeArea())
        .sheet(item: $presentedFlow) { flow in
            quickAddSheet(for: flow)
        }
        .onReceive(NotificationCenter.default.publisher(for: .habitNotificationTapped)) { _ in
            withAnimation(.easeInOut(duration: NorthMotion.quick)) {
                activeTab = .today
            }
        }
        .task {
            let descriptor = FetchDescriptor<Habit>()
            if let habits = try? modelContext.fetch(descriptor) {
                await NotificationService.reconcile(habits: habits)
            }
        }
    }

    @ViewBuilder
    private func quickAddSheet(for flow: QuickAddFlow) -> some View {
        switch flow {
        case .menu:
            QuickAddView { selection in
                // Dismiss the menu sheet, then re-present with the chosen flow
                // after the dismiss animation settles. iOS 17+ handles same-state
                // re-presentation, but a small delay avoids occasional jank.
                presentedFlow = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    switch selection {
                    case .habit: presentedFlow = .habit
                    case .goal: presentedFlow = .goal
                    case .checkIn: presentedFlow = .checkIn
                    }
                }
            }
            .presentationDetents([.fraction(0.45), .medium])
            .presentationDragIndicator(.visible)
        case .habit:
            NavigationStack { CreateEditHabitView() }
        case .goal:
            NavigationStack { CreateGoalView() }
        case .checkIn:
            NavigationStack { DailyCheckInView() }
                .presentationDetents([.large])
        }
    }

    @ViewBuilder
    private var currentTab: some View {
        switch activeTab {
        case .today:
            NavigationStack { HomeView() }
        case .goals:
            NavigationStack { GoalsView() }
        case .reflect:
            NavigationStack { ReflectionView() }
        case .insights:
            NavigationStack { DashboardView() }
        }
    }
}

// MARK: - FloatingTabBar
struct FloatingTabBar: View {
    @Binding var active: MainTabView.Tab
    let onAdd: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            tab(.today, label: "Today", icon: "sparkles")
            tab(.goals, label: "Goals", icon: "target")
            Spacer().frame(width: 56)
            tab(.reflect, label: "Reflect", icon: "book.closed")
            tab(.insights, label: "Insights", icon: "chart.bar")
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, NorthSpacing.xxs)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: NorthRadius.elevated, style: .continuous)
                .fill(AppColors.surfaceElevated.opacity(0.97))
        )
        .overlay(
            RoundedRectangle(cornerRadius: NorthRadius.elevated, style: .continuous)
                .strokeBorder(AppColors.divider, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.24), radius: 28, y: 12)
        .overlay(alignment: .top) {
            addButton.offset(y: -22)
        }
    }

    private func tab(_ tab: MainTabView.Tab, label: String, icon: String) -> some View {
        let isActive = active == tab
        return Button {
            Haptics.softTap()
            withAnimation(.easeInOut(duration: NorthMotion.quick)) {
                active = tab
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: isActive ? .semibold : .regular))
                Text(label)
                    .font(.system(size: 9.5, weight: isActive ? .semibold : .medium))
            }
            .foregroundStyle(isActive ? AppColors.accent : AppColors.textTertiary)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 48)
            .background(
                RoundedRectangle(cornerRadius: NorthRadius.control, style: .continuous)
                    .fill(isActive ? AppColors.accentSoft : .clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }

    private var addButton: some View {
        Button(action: onAdd) {
            ZStack {
                Circle()
                    .fill(AppColors.accent)
                    .frame(width: 54, height: 54)
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .regular))
                    .foregroundStyle(AppColors.onAccent)
            }
            .shadow(color: AppColors.accent.opacity(0.34), radius: 18, y: 8)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add")
    }
}
