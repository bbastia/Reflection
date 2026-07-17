import Charts
import SwiftData
import SwiftUI

struct DashboardView: View {
    @Query(sort: \Goal.createdAt, order: .reverse) private var goals: [Goal]
    @Query(sort: \DailyLog.date, order: .reverse) private var logs: [DailyLog]
    @Query(sort: \DailyAction.date, order: .reverse) private var actions: [DailyAction]
    @Query(sort: \Habit.scheduledTimeMinutes) private var habits: [Habit]
    @Query(sort: \HabitCompletion.date, order: .reverse) private var completions: [HabitCompletion]
    @Query(sort: \CompassLearning.createdAt, order: .reverse) private var compassLearnings: [CompassLearning]

    private let focusCategories: [GoalCategory] = [.health, .money, .mind]
    
    @State private var insightsData: [CategoryInsight] = []
    @State private var isFetchingInsights = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                appBar
                heroCard
                statsGrid
                weeklyHabitsCard
                routineSummariesCard
                heatmapChart
                testedLessons
                gentleInsights
            }
            .padding(.bottom, 120)
        }
        .scrollIndicators(.hidden)
        .navigationBarHidden(true)
        .screenBackground()
        .task(id: goals.count + logs.count + actions.count) {
            await loadInsights()
        }
    }

    // MARK: - AppBar
    private var appBar: some View {
        HStack(alignment: .center, spacing: 12) {
            Spacer().frame(width: 32)

            VStack(spacing: 2) {
                Eyebrow(text: monthLabel)
                Text("Insights")
                    .font(.serif(20))
                    .tracking(-0.1)
                    .foregroundStyle(AppColors.ink)
            }
            .frame(maxWidth: .infinity)

            NavigationLink {
                SettingsView()
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 15))
                    .foregroundStyle(AppColors.ink)
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }

    private var monthLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: .now)
    }

    // MARK: - Hero
    private var heroCard: some View {
        let lifeProgress = ProgressEngine.lifeProgress(goals: goals, logs: logs)

        return VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 18) {
                ProgressRingView(
                    progress: lifeProgress,
                    size: 130,
                    lineWidth: 8,
                    accent: AppColors.ink,
                    title: "Balance"
                )
                VStack(alignment: .leading, spacing: 6) {
                    Eyebrow(text: "This month")
                    (Text("A calm view of how the ") + Text("areas").italic() + Text(" move together."))
                        .font(.serif(20))
                        .tracking(-0.1)
                        .foregroundStyle(AppColors.ink)
                        .lineSpacing(2)
                }
                Spacer(minLength: 0)
            }

            VStack(spacing: 10) {
                ForEach(focusCategories, id: \.self) { category in
                    let progress = ProgressEngine.categoryProgress(category: category, goals: goals, logs: logs)
                    HStack(spacing: 12) {
                        HStack(spacing: 6) {
                            CategoryDot(category: category)
                            Text(category.title)
                                .font(.system(size: 12.5, weight: .semibold))
                                .foregroundStyle(AppColors.ink)
                        }
                        .frame(width: 88, alignment: .leading)

                        ThinBar(value: progress, accent: category.accentColor, height: 5)

                        SerifPercent(value: progress, size: 16)
                            .frame(width: 56, alignment: .trailing)
                    }
                }
            }
        }
        .padding(20)
        .premiumCard(elevated: true)
        .padding(.horizontal, 18)
    }

    // MARK: - Stats grid (2x2)
    private var statsGrid: some View {
        let activeCount = goals.filter { !$0.isCompleted }.count
        let completedCount = goals.filter(\.isCompleted).count
        let stats: [(title: String, value: String, icon: String)] = [
            ("Active goals", "\(activeCount)", "target"),
            ("Completed", "\(completedCount)", "checkmark"),
            ("Best streak", "\(bestStreak)d", "flame"),
            ("Focus areas", "\(focusCategories.count)", "sparkles"),
        ]

        return LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            ForEach(0..<stats.count, id: \.self) { idx in
                let stat = stats[idx]
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Eyebrow(text: stat.title)
                        Spacer()
                        Image(systemName: stat.icon)
                            .font(.system(size: 12))
                            .foregroundStyle(AppColors.ink3)
                    }
                    Text(stat.value)
                        .font(.serif(34))
                        .tracking(-0.4)
                        .foregroundStyle(AppColors.ink)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .premiumCard()
            }
        }
        .padding(.horizontal, 18)
    }

    // MARK: - Weekly habits
    private var weeklyHabitsCard: some View {
        let weekStart = Calendar.current.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        let weekly = HabitCompletionService.weeklyStats(
            for: habits,
            completions: completions,
            weekStart: weekStart
        )
        let activeHabits = habits.filter { !$0.isArchived }

        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("This week's habits")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.ink)
                Spacer()
                Text(activeHabits.isEmpty ? "" : "\(activeHabits.count) tracked")
                    .font(.system(size: 11))
                    .foregroundStyle(AppColors.ink3)
            }
            .padding(.horizontal, 4)

            HStack(alignment: .center, spacing: 18) {
                ProgressRingView(
                    progress: weekly.percent,
                    size: 86,
                    lineWidth: 6,
                    accent: AppColors.mind,
                    title: "Weekly"
                )

                VStack(alignment: .leading, spacing: 6) {
                    Eyebrow(text: "Reminders kept")
                    if weekly.scheduled == 0 {
                        Text("Add a habit to start the week.")
                            .font(.serif(16))
                            .foregroundStyle(AppColors.ink)
                            .lineSpacing(2)
                    } else {
                        Text("\(weekly.completed) of \(weekly.scheduled)")
                            .font(.serif(22))
                            .tracking(-0.1)
                            .foregroundStyle(AppColors.ink)
                        Text(weeklyHabitsCopy(percent: weekly.percent))
                            .font(.system(size: 12))
                            .foregroundStyle(AppColors.ink2)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(18)
            .premiumCard()
        }
        .padding(.horizontal, 18)
    }

    private func weeklyHabitsCopy(percent: Double) -> String {
        switch percent {
        case 0.85...: return "A calm, sustained week."
        case 0.5..<0.85: return "Holding steady. Keep the small steps."
        case 0.0..<0.5: return "Pick one habit to anchor today."
        default: return ""
        }
    }

    // MARK: - Per-routine summary
    private var routineSummariesCard: some View {
        let weekStart = Calendar.current.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        let summaries = HabitCompletionService.routineSummaries(
            habits: habits,
            completions: completions,
            weekStart: weekStart
        )

        if summaries.isEmpty {
            return AnyView(EmptyView())
        }

        return AnyView(
            VStack(alignment: .leading, spacing: 10) {
                Text("By routine")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.ink)
                    .padding(.horizontal, 4)

                VStack(spacing: 0) {
                    ForEach(Array(summaries.enumerated()), id: \.element.id) { index, summary in
                        VStack(spacing: 0) {
                            HStack(spacing: 14) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(summary.displayName)
                                        .font(.system(size: 13.5, weight: .semibold))
                                        .foregroundStyle(AppColors.ink)
                                    Text("\(summary.habitCount) habit\(summary.habitCount == 1 ? "" : "s")")
                                        .font(.system(size: 11))
                                        .foregroundStyle(AppColors.ink3)
                                }
                                .frame(width: 110, alignment: .leading)

                                ThinBar(value: summary.weekly.percent, accent: AppColors.ink, height: 5)

                                SerifPercent(value: summary.weekly.percent, size: 14)
                                    .frame(width: 48, alignment: .trailing)
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)

                            if index < summaries.count - 1 {
                                Rectangle()
                                    .fill(AppColors.lineSoft)
                                    .frame(height: 1)
                                    .padding(.horizontal, 18)
                            }
                        }
                    }
                }
                .premiumCard()
            }
            .padding(.horizontal, 18)
        )
    }

    // MARK: - 30-Day Heatmap
    private var heatmapChart: some View {
        let data = heatmapData
        let totalActions = data.reduce(0) { $0 + $1.count }

        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("Atomic momentum")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.ink)
                Spacer()
                Text("\(totalActions) actions")
                    .font(.system(size: 11))
                    .foregroundStyle(AppColors.ink3)
            }
            .padding(.horizontal, 4)

            let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
            
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(data) { item in
                    let intensity = min(Double(item.count) / 3.0, 1.0)
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(item.count > 0 ? AppColors.health.opacity(0.3 + (0.7 * intensity)) : AppColors.ink.opacity(0.04))
                        .aspectRatio(1.0, contentMode: .fit)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .strokeBorder(item.isToday ? AppColors.ink : Color.clear, lineWidth: 1.5)
                        )
                }
            }
            .padding(18)
            .premiumCard()
        }
        .padding(.horizontal, 18)
    }

    // MARK: - Tested Compass lessons
    @ViewBuilder
    private var testedLessons: some View {
        if let learning = compassLearnings.first {
            let presentation = NorthPresentation.verdict(learning.verdict)
            VStack(alignment: .leading, spacing: NorthSpacing.sm) {
                NorthSectionHeader(title: "Tested lesson", detail: learning.createdAt.formatted(date: .abbreviated, time: .omitted))
                VStack(alignment: .leading, spacing: NorthSpacing.sm) {
                    HStack {
                        NorthStatusPill(title: presentation.title, symbol: presentation.symbol, role: presentation.role)
                        Spacer()
                        Text("\(Int((learning.adherenceRate * 100).rounded()))% adherence")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(AppColors.textTertiary)
                    }
                    Text(learning.title)
                        .font(.serif(20))
                        .foregroundStyle(AppColors.textPrimary)
                    EditorialBody(text: learning.summary, size: 12.5)
                    Text("Based on \(learning.baselineSampleCount) baseline and \(learning.experimentSampleCount) experiment days. This is a personal test, not proof of cause.")
                        .font(.system(size: 10.5))
                        .foregroundStyle(AppColors.textTertiary)
                }
                .padding(NorthSpacing.lg)
                .northCard(.learning)
                .accessibilityElement(children: .combine)
            }
            .padding(.horizontal, NorthSpacing.lg)
        }
    }

    // MARK: - Gentle insights
    private var gentleInsights: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Gentle insights")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppColors.ink)
                .padding(.leading, 4)

            VStack(spacing: 10) {
                if isFetchingInsights && insightsData.isEmpty {
                    ProgressView()
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding()
                } else {
                    ForEach(Array(insightsData.enumerated()), id: \.offset) { _, insight in
                    HStack(alignment: .top, spacing: 12) {
                        Circle()
                            .fill(insight.category.softColor)
                            .frame(width: 32, height: 32)
                            .overlay(
                                Image(systemName: "sparkles")
                                    .font(.system(size: 13))
                                    .foregroundStyle(insight.category.accentColor)
                            )
                        Text(insight.text)
                            .font(.serif(15.5))
                            .tracking(-0.05)
                            .foregroundStyle(AppColors.ink)
                            .lineSpacing(2)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(AppColors.paper)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(AppColors.lineSoft, lineWidth: 1)
                    )
                    }
                }
            }
        }
        .padding(.horizontal, 18)
    }

    private struct CategoryInsight {
        let text: String
        let category: GoalCategory
    }

    private func loadInsights() async {
        guard !isFetchingInsights else { return }
        isFetchingInsights = true
        
        let texts = LocalInsightEngine.dashboardInsights(
            goals: goals,
            logs: logs,
            actions: actions
        )
        
        let cycle: [GoalCategory] = [.mind, .money, .health]
        insightsData = texts.enumerated().map { idx, text in
            CategoryInsight(text: text, category: cycle[idx % cycle.count])
        }
        
        isFetchingInsights = false
    }

    // MARK: - Data
    private struct DayCount: Identifiable {
        let id = UUID()
        let date: Date
        let count: Int
        let isToday: Bool
        var dayLabel: String {
            date.formatted(.dateTime.weekday(.abbreviated))
        }
    }

    private var heatmapData: [DayCount] {
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -27, to: .now) ?? .now
        return (0..<28).map { offset -> DayCount in
            let date = calendar.date(byAdding: .day, value: offset, to: start) ?? .now
            let count = actions.filter { $0.isCompleted && calendar.isDate($0.date, inSameDayAs: date) }.count
            return DayCount(
                date: date,
                count: count,
                isToday: calendar.isDateInToday(date)
            )
        }
    }

    private var bestStreak: Int {
        let completedDates = actions
            .filter(\.isCompleted)
            .map { Calendar.current.startOfDay(for: $0.date) }

        guard !completedDates.isEmpty else { return 0 }

        let uniqueDates = Array(Set(completedDates)).sorted()
        var best = 1
        var current = 1

        for index in 1..<uniqueDates.count {
            let previous = uniqueDates[index - 1]
            let date = uniqueDates[index]
            let dayDelta = Calendar.current.dateComponents([.day], from: previous, to: date).day ?? 0
            if dayDelta == 1 {
                current += 1
                best = max(best, current)
            } else if dayDelta > 1 {
                current = 1
            }
        }
        return best
    }
}
