import Charts
import SwiftData
import SwiftUI

struct GoalDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \DailyLog.date, order: .forward) private var logs: [DailyLog]
    @Query(sort: \DailyAction.date, order: .forward) private var actions: [DailyAction]
    @Query(sort: \Goal.createdAt, order: .forward) private var allGoals: [Goal]

    let goal: Goal

    @State private var activeSheet: ActiveSheet?
    @State private var showDeleteAlert = false
    @State private var suggestedActionText = "Thinking of a small step..."

    enum ActiveSheet: Identifiable {
        case edit, addSubGoal
        var id: Self { self }
    }

    var body: some View {
        // Compute heavy derived values once per body render.
        let descendants = ProgressEngine.descendantIDs(of: goal, in: allGoals)
        let relatedGoalIDs = descendants.union([goal.id])
        let relatedLogs = logs.filter { log in
            guard let id = log.linkedGoalId else { return log.category == goal.category }
            return relatedGoalIDs.contains(id)
        }
        let relatedActions = actions.filter { action in
            guard let id = action.linkedGoalId else { return action.category == goal.category }
            return relatedGoalIDs.contains(id)
        }
        let snapshot = ProgressEngine.snapshot(
            for: goal, in: allGoals,
            logs: relatedLogs, actions: relatedActions
        )
        let ancestors = ProgressEngine.ancestors(of: goal, in: allGoals)
        let children = ProgressEngine.childGoals(of: goal, in: allGoals)
        let childSnapshots: [UUID: ProgressSnapshot] = Dictionary(
            uniqueKeysWithValues: children.map { child in
                (child.id, ProgressEngine.snapshot(for: child, in: allGoals, logs: logs, actions: actions))
            }
        )
        let accent = goal.category.accentColor

        return ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                appBar

                if !ancestors.isEmpty {
                    breadcrumb(ancestors: ancestors, accent: accent)
                        .padding(.horizontal, 18)
                }

                hero(snapshot: snapshot, accent: accent)
                    .padding(.horizontal, 18)

                progressBreakdown(snapshot: snapshot, accent: accent)
                    .padding(.horizontal, 18)

                subGoals(children: children, snapshots: childSnapshots, accent: accent)
                    .padding(.horizontal, 18)

                progressChart(relatedLogs: relatedLogs, accent: accent)
                    .padding(.horizontal, 18)

                if goal.category != .health && goal.category != .money {
                    InsightCardView(
                        text: suggestedActionText,
                        symbol: "sparkles",
                        accent: accent,
                        eyebrow: "Today's nudge"
                    )
                    .padding(.horizontal, 18)
                }

                completionButton
                    .padding(.horizontal, 18)
                    .padding(.top, 4)
                    .padding(.bottom, 30)
            }
        }
        .scrollIndicators(.hidden)
        .navigationBarHidden(true)
        .sheet(item: $activeSheet) { sheet in
            NavigationStack {
                switch sheet {
                case .edit:
                    CreateGoalView(goal: goal)
                case .addSubGoal:
                    CreateGoalView(parentGoal: goal)
                }
            }
        }
        .alert("Delete goal?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive, action: deleteGoal)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes the goal from your local \(AppBrand.name) data.")
        }
        .screenBackground()
        .task(id: goal.id) {
            suggestedActionText = LocalInsightEngine.suggestedAction(for: goal)
        }
    }

    // MARK: - AppBar
    private var appBar: some View {
        HStack(alignment: .center, spacing: 12) {
            Button {
                Haptics.softTap()
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(AppColors.ink)
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)

            VStack(spacing: 2) {
                Text("\(goal.resolvedLevel.title) Goal".uppercased())
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(1.9)
                    .foregroundStyle(AppColors.ink3)
                Text(goal.title)
                    .font(.serif(20))
                    .tracking(-0.1)
                    .foregroundStyle(AppColors.ink)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)

            Menu {
                if goal.resolvedLevel.canHaveChildren {
                    Button {
                        activeSheet = .addSubGoal
                    } label: {
                        Label("Add sub-goal", systemImage: "plus.square.on.square")
                    }
                }
                Button {
                    activeSheet = .edit
                } label: {
                    Label("Edit", systemImage: "pencil")
                }
                Divider()
                Button(role: .destructive) {
                    showDeleteAlert = true
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(AppColors.ink)
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.top, 6)
        .padding(.bottom, 4)
    }

    // MARK: - Breadcrumb
    private func breadcrumb(ancestors: [Goal], accent: Color) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(ancestors) { ancestor in
                    NavigationLink(value: ancestor.id) {
                        Text(ancestor.title)
                            .font(.system(size: 11))
                            .foregroundStyle(AppColors.ink3)
                            .lineLimit(1)
                    }
                    Image(systemName: "chevron.right")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(AppColors.ink3.opacity(0.5))
                }

                Text("This goal")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(accent)
            }
        }
    }

    // MARK: - Hero
    private func hero(snapshot: ProgressSnapshot, accent: Color) -> some View {
        let monthDelta = self.monthDelta()

        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 18) {
                ProgressRingView(
                    progress: snapshot.outcomeProgress,
                    size: 128,
                    lineWidth: 8,
                    accent: accent,
                    title: "Outcome"
                )

                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        CategoryIconBadge(category: goal.category, size: 26, cornerRadius: 8, iconSize: 13)
                        Eyebrow(text: "\(goal.resolvedLevel.title) · \(goal.category.title)", color: accent)
                    }

                    Text(snapshot.status.title)
                        .font(.serif(24))
                        .tracking(-0.2)
                        .foregroundStyle(AppColors.ink)

                    EditorialBody(text: snapshot.status.supportiveText, size: 12.5)
                }

                Spacer(minLength: 0)
            }

            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(goal.currentValue.formatted(.number.precision(.fractionLength(0...1))))
                    .font(.serif(44))
                    .tracking(-0.6)
                    .foregroundStyle(AppColors.ink)

                HStack(spacing: 0) {
                    Text("of ")
                        .font(.system(size: 13))
                        .foregroundStyle(AppColors.ink2)
                    Text("\(goal.targetValue.formatted(.number.precision(.fractionLength(0...1)))) \(goal.unit)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppColors.ink)
                }

                Spacer(minLength: 0)

                if let delta = monthDelta {
                    HStack(spacing: 4) {
                        Image(systemName: delta < 0 ? "arrow.down" : "arrow.up")
                            .font(.system(size: 11, weight: .semibold))
                        Text("\(abs(delta).formatted(.number.precision(.fractionLength(0...1)))) \(goal.unit) this month")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(accent)
                }
            }
        }
        .padding(20)
        .premiumCard(elevated: true)
    }

    private func monthDelta() -> Double? {
        let calendar = Calendar.current
        guard let monthAgo = calendar.date(byAdding: .day, value: -30, to: .now) else { return nil }
        let relevant = logs
            .filter { ($0.linkedGoalId == goal.id) && $0.date >= monthAgo }
            .sorted { $0.date < $1.date }
        guard let first = relevant.first, let last = relevant.last, first.id != last.id else { return nil }
        return last.value - first.value
    }

    // MARK: - Progress breakdown
    private func progressBreakdown(snapshot: ProgressSnapshot, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Progress breakdown")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppColors.ink)
                .padding(.horizontal, 4)

            HStack(alignment: .top, spacing: 14) {
                metricCell(title: "Outcome", value: snapshot.outcomeProgress, accent: accent)
                metricCell(title: "Actions", value: snapshot.actionConsistency, accent: AppColors.mind)
                metricCell(title: "Timeline", value: snapshot.timelineProgress, accent: AppColors.growth)
            }
            .padding(16)
            .premiumCard()
        }
    }

    private func metricCell(title: String, value: Double, accent: Color) -> some View {
        VStack(spacing: 8) {
            SerifPercent(value: value, size: 24)
            Eyebrow(text: title)
            ThinBar(value: value, accent: accent, height: 3)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Sub-goals
    private func subGoals(children: [Goal], snapshots: [UUID: ProgressSnapshot], accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Sub-goals")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppColors.ink)
                    Text(subGoalSubtitle(count: children.count))
                        .font(.system(size: 11))
                        .foregroundStyle(AppColors.ink3)
                }
                Spacer()
                if goal.resolvedLevel.canHaveChildren {
                    Button {
                        activeSheet = .addSubGoal
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "plus")
                                .font(.system(size: 10, weight: .semibold))
                            Text("Add")
                                .font(.system(size: 11, weight: .semibold))
                        }
                        .foregroundStyle(accent)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 4)

            if children.isEmpty {
                Text(goal.resolvedLevel.canHaveChildren
                     ? "Add the next smaller step so daily action can roll up into this goal."
                     : "Daily goals can't contain sub-goals.")
                    .font(.system(size: 12.5))
                    .foregroundStyle(AppColors.ink2)
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(AppColors.paper)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(AppColors.lineSoft, lineWidth: 1)
                    )
            } else {
                VStack(spacing: 8) {
                    ForEach(children) { child in
                        if let childSnapshot = snapshots[child.id] {
                            NavigationLink(value: child.id) {
                                subGoalRow(child: child, snapshot: childSnapshot, accent: accent)
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button("Promote") { promote(child) }
                            }
                        }
                    }
                }
            }
        }
    }

    private func subGoalRow(child: Goal, snapshot: ProgressSnapshot, accent: Color) -> some View {
        HStack(spacing: 12) {
            ProgressRingView(
                progress: snapshot.outcomeProgress,
                size: 42,
                lineWidth: 4,
                accent: accent,
                showCenter: false
            )
            VStack(alignment: .leading, spacing: 2) {
                Text(child.title)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(AppColors.ink)
                    .lineLimit(1)
                Text(child.resolvedLevel.title)
                    .font(.system(size: 11))
                    .foregroundStyle(AppColors.ink3)
            }
            Spacer(minLength: 0)
            StatusPill(status: snapshot.status)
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

    private func subGoalSubtitle(count: Int) -> String {
        if count == 0 { return "" }
        if count == 1 { return "1 goal rolling up" }
        return "\(count) goals rolling up"
    }

    // MARK: - Chart
    private func progressChart(relatedLogs: [DailyLog], accent: Color) -> some View {
        let chartLogs = relevantChartLogs(from: relatedLogs)

        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("Progress over time")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.ink)
                Spacer()
                Text("Last 8 weeks")
                    .font(.system(size: 11))
                    .foregroundStyle(AppColors.ink3)
            }
            .padding(.horizontal, 4)

            if chartLogs.isEmpty {
                Text("Your daily progress will appear here as you log check-ins.")
                    .font(.system(size: 12.5))
                    .foregroundStyle(AppColors.ink2)
                    .padding(20)
                    .frame(maxWidth: .infinity)
                    .premiumCard()
            } else {
                Chart(chartLogs) { log in
                    AreaMark(
                        x: .value("Date", log.date),
                        y: .value("Value", log.value)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [accent.opacity(0.22), accent.opacity(0)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    LineMark(
                        x: .value("Date", log.date),
                        y: .value("Value", log.value)
                    )
                    .foregroundStyle(accent)
                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    PointMark(
                        x: .value("Date", log.date),
                        y: .value("Value", log.value)
                    )
                    .symbolSize(28)
                    .foregroundStyle(AppColors.paperHi)
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                        AxisValueLabel()
                            .font(.system(size: 10))
                            .foregroundStyle(AppColors.ink3)
                    }
                }
                .chartYAxis(.hidden)
                .frame(height: 150)
                .padding(16)
                .premiumCard()
            }
        }
    }

    private func relevantChartLogs(from relatedLogs: [DailyLog]) -> [DailyLog] {
        relatedLogs.filter { log in
            switch goal.goalType {
            case .weight: log.logType == .weight
            case .money: log.logType == .savings || log.logType == .investment
            case .mood: log.logType == .mood
            default: log.value > 0
            }
        }
    }

    // MARK: - Completion CTA
    private var completionButton: some View {
        PrimaryButton(
            title: goal.isCompleted ? "Mark goal active" : "Mark goal completed",
            systemImage: goal.isCompleted ? "arrow.uturn.left" : "checkmark"
        ) {
            toggleCompleted()
        }
    }

    // MARK: - Actions
    private func promote(_ child: Goal) {
        child.parentGoalId = goal.parentGoalId
        child.resolvedLevel = goal.resolvedLevel
        child.updatedAt = .now
        try? modelContext.save()
        Haptics.softTap()
    }

    private func toggleCompleted() {
        goal.isCompleted.toggle()
        goal.updatedAt = .now
        try? modelContext.save()
        if goal.isCompleted { Haptics.success() }
    }

    private func deleteGoal() {
        modelContext.delete(goal)
        try? modelContext.save()
        dismiss()
    }
}
