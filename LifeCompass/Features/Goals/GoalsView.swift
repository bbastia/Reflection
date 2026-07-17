import SwiftData
import SwiftUI

struct GoalsView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Goal.createdAt, order: .reverse) private var goals: [Goal]
    @Query(sort: \DailyLog.date, order: .reverse) private var logs: [DailyLog]
    @Query(sort: \DailyAction.date, order: .reverse) private var actions: [DailyAction]

    @State private var isCreatingGoal = false
    @State private var selectedTab: ListTab = .all

    enum ListTab: String, CaseIterable, Identifiable {
        case all = "All"
        case active = "Active"
        case completed = "Completed"
        var id: String { rawValue }
    }

    private var filteredGoals: [Goal] {
        switch selectedTab {
        case .all: goals
        case .active: goals.filter { !$0.isCompleted }
        case .completed: goals.filter(\.isCompleted)
        }
    }

    private var activeCount: Int { goals.filter { !$0.isCompleted }.count }
    private var completedCount: Int { goals.filter(\.isCompleted).count }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                header
                tabs

                if filteredGoals.isEmpty {
                    EmptyStateView(
                        title: "Start with one small goal.",
                        message: "Create your first \(AppBrand.name) goal and the app will turn it into daily progress.",
                        buttonTitle: "Create Your First Goal",
                        systemImage: "target"
                    ) {
                        isCreatingGoal = true
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 40)
                } else {
                    if let topGoal = filteredGoals.first {
                        featureCard(for: topGoal)
                            .padding(.horizontal, 18)
                    }

                    VStack(spacing: 10) {
                        ForEach(filteredGoals.dropFirst()) { goal in
                            NavigationLink(value: goal.id) {
                                GoalCardView(
                                    goal: goal,
                                    snapshot: ProgressEngine.snapshot(for: goal, in: goals, logs: logs, actions: actions)
                                )
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button(goal.isCompleted ? "Mark Active" : "Mark Completed") { toggleCompleted(goal) }
                                Button("Delete", role: .destructive) { delete(goal) }
                            }
                        }
                    }
                    .padding(.horizontal, 18)

                    customGoalCTA
                        .padding(.horizontal, 18)
                        .padding(.top, 4)
                }
            }
            .padding(.bottom, 120)
        }
        .scrollIndicators(.hidden)
        .navigationBarHidden(true)
        .sheet(isPresented: $isCreatingGoal) {
            NavigationStack {
                CreateGoalView()
            }
            .presentationDetents([.large])
        }
        .navigationDestination(for: UUID.self) { goalID in
            if let destinationGoal = goals.first(where: { $0.id == goalID }) {
                GoalDetailView(goal: destinationGoal)
            } else {
                EmptyStateView(
                    title: "Goal not found",
                    message: "This goal may have been deleted.",
                    systemImage: "exclamationmark.triangle"
                )
                .padding()
                .screenBackground()
            }
        }
        .screenBackground()
    }

    // MARK: - Header
    private var header: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 6) {
                Eyebrow(text: "\(activeCount) active · \(completedCount) completed")
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("Your")
                        .font(.serif(36))
                        .tracking(-0.4)
                        .foregroundStyle(AppColors.ink)
                    Text("goals")
                        .font(.serif(36))
                        .italic()
                        .tracking(-0.4)
                        .foregroundStyle(AppColors.ink)
                }
            }

            Spacer(minLength: 0)

            Button {
                isCreatingGoal = true
            } label: {
                Circle()
                    .fill(AppColors.accent)
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(AppColors.onAccent)
                    )
                    .shadow(color: AppColors.accent.opacity(0.24), radius: 14, y: 7)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Add Goal")
        }
        .padding(.horizontal, 22)
        .padding(.top, 4)
    }

    // MARK: - Tabs
    private var tabs: some View {
        NorthSegmentedControl(values: ListTab.allCases, selection: $selectedTab) { $0.rawValue }
        .padding(.horizontal, 22)
    }

    // MARK: - Feature card (first goal)
    private func featureCard(for goal: Goal) -> some View {
        let snapshot = ProgressEngine.snapshot(for: goal, in: goals, logs: logs, actions: actions)
        return NavigationLink(value: goal.id) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 14) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            CategoryDot(category: goal.category)
                            Eyebrow(text: "\(goal.category.title) · \(goal.resolvedLevel.title)", color: goal.category.accentColor)
                        }

                        Text(goal.title)
                            .font(.serif(22))
                            .tracking(-0.2)
                            .foregroundStyle(AppColors.ink)
                            .lineSpacing(2)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)

                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(currentText(goal))
                                .font(.serif(32))
                                .tracking(-0.4)
                                .foregroundStyle(AppColors.ink)
                            Text("of \(targetText(goal))")
                                .font(.system(size: 12))
                                .foregroundStyle(AppColors.ink3)
                        }
                    }

                    Spacer(minLength: 0)

                    ProgressRingView(
                        progress: snapshot.outcomeProgress,
                        size: 92,
                        lineWidth: 6,
                        accent: goal.category.accentColor,
                        showCenter: true
                    )
                }

                ThinBar(value: snapshot.outcomeProgress, accent: goal.category.accentColor, height: 4)

                HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "calendar")
                            .font(.system(size: 12))
                            .foregroundStyle(AppColors.ink3)
                        Text(deadlineText(goal))
                            .font(.system(size: 12))
                            .foregroundStyle(AppColors.ink3)
                    }
                    Spacer()
                    StatusPill(status: snapshot.status)
                }
            }
            .padding(20)
            .northCard(.elevated)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(goal.isCompleted ? "Mark Active" : "Mark Completed") { toggleCompleted(goal) }
            Button("Delete", role: .destructive) { delete(goal) }
        }
    }

    // MARK: - Custom goal CTA
    private var customGoalCTA: some View {
        Button {
            isCreatingGoal = true
        } label: {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(LinearGradient(
                        colors: [AppColors.healthSoft, AppColors.mindSoft],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: "sparkles")
                            .font(.system(size: 14))
                            .foregroundStyle(AppColors.accent)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text("Build a custom goal")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(AppColors.ink)
                    Text("Name your own area, pick a color, choose any metric.")
                        .font(.system(size: 11.5))
                        .foregroundStyle(AppColors.ink2)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                Circle()
                    .fill(AppColors.accent)
                    .frame(width: 30, height: 30)
                    .overlay(
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(AppColors.onAccent)
                    )
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(AppColors.surfaceElevated)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                    .foregroundStyle(AppColors.accent.opacity(0.32))
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Helpers
    private func currentText(_ goal: Goal) -> String {
        formatted(goal.currentValue, unit: goal.unit, condensed: true)
    }

    private func targetText(_ goal: Goal) -> String {
        formatted(goal.targetValue, unit: goal.unit, condensed: false)
    }

    private func formatted(_ value: Double, unit: String, condensed: Bool) -> String {
        if unit == "₹" || unit == "$" || unit == "€" {
            return "\(unit)\(value.formatted(.number.precision(.fractionLength(0))))"
        }
        if unit.isEmpty {
            return value.formatted(.number.precision(.fractionLength(0...1)))
        }
        let valueText = value.formatted(.number.precision(.fractionLength(0...1)))
        return condensed ? valueText : "\(valueText) \(unit)"
    }

    private func deadlineText(_ goal: Goal) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let dateString = formatter.string(from: goal.deadline)
        let days = Calendar.current.dateComponents([.day], from: .now, to: goal.deadline).day ?? 0
        if days > 0 {
            return "Due \(dateString) · \(days) days"
        } else if days == 0 {
            return "Due today"
        } else {
            return "Past due"
        }
    }

    private func toggleCompleted(_ goal: Goal) {
        goal.isCompleted.toggle()
        goal.updatedAt = .now
        if goal.isCompleted {
            Haptics.success()
        }
        try? modelContext.save()
    }

    private func delete(_ goal: Goal) {
        modelContext.delete(goal)
        try? modelContext.save()
    }
}
