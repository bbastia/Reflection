import SwiftData
import SwiftUI

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("judgeDemoEnabled") private var judgeDemoEnabled = false

    @Query(sort: \Goal.createdAt, order: .reverse) private var goals: [Goal]
    @Query(sort: \DailyLog.date, order: .reverse) private var logs: [DailyLog]
    @Query(sort: \DailyAction.date, order: .reverse) private var actions: [DailyAction]
    @Query(sort: \Habit.scheduledTimeMinutes) private var habits: [Habit]
    @Query(sort: \HabitCompletion.date, order: .reverse) private var completions: [HabitCompletion]
    @Query(sort: \GeneratedCompass.generatedAt, order: .reverse) private var compassDrafts: [GeneratedCompass]
    @Query(sort: \CompassExperiment.createdAt, order: .reverse) private var compassExperiments: [CompassExperiment]
    @Query(sort: \CompassLearning.createdAt, order: .reverse) private var compassLearnings: [CompassLearning]

    @State private var animateCards = false
    @State private var isCreatingGoal = false
    @State private var homeInsightText = "Reflecting on your progress..."
    @State private var suggestedActions: [UUID: String] = [:]

    private var activeGoals: [Goal] { goals.filter { !$0.isCompleted } }

    private var todayPlanItems: [TodayPlanItem] {
        HabitCompletionService.todayPlan(
            habits: habits,
            completions: completions,
            actions: actions
        )
    }

    private var groupedTodayPlan: [(tag: String?, items: [TodayPlanItem])] {
        HabitCompletionService.groupedTodayPlan(todayPlanItems)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header

                if goals.isEmpty {
                    EmptyStateView(
                        title: "Start with one small goal.",
                        message: "Create a goal in health, money, or mind. Your daily progress will appear here.",
                        buttonTitle: "Create Your First Goal",
                        systemImage: "target"
                    ) {
                        isCreatingGoal = true
                    }
                    .padding(.horizontal, 18)
                } else {
                    heroCard
                        .padding(.horizontal, 18)

                    compassLoopCard
                        .padding(.horizontal, 18)

                    todaysPlan
                        .padding(.horizontal, 18)

                    InsightCardView(
                        text: homeInsightText,
                        symbol: "sparkles",
                        accent: AppColors.mind,
                        eyebrow: "Gentle insight"
                    )
                    .padding(.horizontal, 18)

                    quickCheckIns
                        .padding(.horizontal, 18)
                        .padding(.bottom, 120)
                }
            }
            .opacity(animateCards ? 1 : 0)
            .offset(y: animateCards ? 0 : 12)
        }
        .scrollIndicators(.hidden)
        .navigationBarHidden(true)
        .sheet(isPresented: $isCreatingGoal) {
            NavigationStack {
                CreateGoalView()
            }
        }
        .screenBackground()
        .onAppear {
            withAnimation(.easeOut(duration: 0.42)) {
                animateCards = true
            }
        }
        .task(id: goals.count + logs.count + actions.count + habits.count + completions.count) {
            homeInsightText = LocalInsightEngine.homeInsight(
                goals: goals,
                logs: logs,
                actions: actions
            )
            for goal in activeGoals.prefix(3) {
                suggestedActions[goal.id] = LocalInsightEngine.suggestedAction(for: goal)
            }
        }
    }

    private var compassLoopCard: some View {
        NavigationLink {
            CompassLoopView()
        } label: {
            HStack(alignment: .center, spacing: NorthSpacing.sm) {
                ZStack {
                    Circle()
                        .fill(AppColors.accentSoft)
                        .frame(width: 42, height: 42)
                    Image(systemName: "location.north.circle.fill")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(AppColors.accent)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: NorthSpacing.xs) {
                        Eyebrow(text: "Compass Loop")
                        if judgeDemoEnabled && compassDrafts.isEmpty && !compassExperiments.contains(where: \.isActive) {
                            NorthStatusPill(title: "Demo ready", symbol: "sparkles", role: .success)
                        } else if !compassDrafts.isEmpty || compassExperiments.contains(where: \.isActive) {
                            NorthStatusPill(title: "New", role: .primary)
                        }
                    }
                    Text(compassCardTitle)
                        .font(.serif(18))
                        .foregroundStyle(AppColors.textPrimary)
                        .lineLimit(2)
                    Text(compassCardDetail)
                        .font(.system(size: 11.5))
                        .foregroundStyle(AppColors.textSecondaryStrong)
                        .lineLimit(2)
                }

                Spacer(minLength: 0)
                Image(systemName: "arrow.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(AppColors.accent)
            }
            .padding(NorthSpacing.md)
            .northCard(.evidence)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens Compass Loop")
    }

    private var compassCardTitle: String {
        if compassExperiments.contains(where: \.isActive) { return "Your seven-day experiment is in motion." }
        if !compassDrafts.isEmpty { return "A private hypothesis is ready to review." }
        if let latest = compassLearnings.first { return latest.title }
        if judgeDemoEnabled { return "Your 21-day story is ready to explore." }
        return "Look for a pattern worth testing."
    }

    private var compassCardDetail: String {
        if compassExperiments.contains(where: \.isActive) { return "Track the habit and keep logging your outcome." }
        if !compassDrafts.isEmpty { return "Edit the small experiment before you approve it." }
        if !compassLearnings.isEmpty { return "Your latest tested lesson is saved on this device." }
        if judgeDemoEnabled { return "Open the evidence, review what leaves your phone, then generate live." }
        return "\(AppBrand.name) compares typed, dated records on your phone."
    }

    // MARK: - Header
    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Eyebrow(text: dateLabel)
                Text(greeting + ",")
                    .font(.serif(34))
                    .tracking(-0.3)
                    .foregroundStyle(AppColors.ink)
                Text("friend.")
                    .font(.serif(34))
                    .italic()
                    .tracking(-0.3)
                    .foregroundStyle(AppColors.ink2)
            }

            Spacer(minLength: 0)

            NavigationLink {
                SettingsView()
            } label: {
                Circle()
                    .fill(AppColors.paperHi)
                    .frame(width: 38, height: 38)
                    .overlay(
                        Circle().strokeBorder(AppColors.line, lineWidth: 1)
                    )
                    .overlay(
                        Image(systemName: "gearshape")
                            .font(.system(size: 14))
                            .foregroundStyle(AppColors.ink)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Settings")
        }
        .padding(.horizontal, 22)
        .padding(.top, 4)
    }

    private var dateLabel: String {
        let f = DateFormatter()
        f.dateFormat = "EEE · MMM d"
        return f.string(from: .now)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default: return "Welcome back"
        }
    }

    // MARK: - Hero card
    private var heroCard: some View {
        let lifeProgress = ProgressEngine.lifeProgress(goals: goals, logs: logs)
        let primaryCategories: [GoalCategory] = [.health, .money, .mind]

        return VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .center, spacing: 18) {
                ProgressRingView(
                    progress: lifeProgress,
                    size: 120,
                    lineWidth: 7,
                    accent: AppColors.ink,
                    title: "Today",
                    hero: true
                )

                VStack(alignment: .leading, spacing: 6) {
                    Eyebrow(text: "Life balance")
                    Text(supportiveCopy(for: lifeProgress))
                        .font(.serif(20))
                        .tracking(-0.1)
                        .foregroundStyle(AppColors.ink)
                        .lineSpacing(2)
                    EditorialBody(text: secondaryCopy(for: lifeProgress), size: 12.5)
                }

                Spacer(minLength: 0)
            }

            HStack(spacing: 10) {
                ForEach(primaryCategories, id: \.self) { category in
                    let progress = ProgressEngine.categoryProgress(category: category, goals: goals, logs: logs)
                    CategoryCardView(category: category, progress: progress, subtitle: "")
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(LinearGradient(
                    colors: [AppColors.paperHi, AppColors.paper],
                    startPoint: .top, endPoint: .bottom
                ))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(AppColors.lineSoft, lineWidth: 1)
        )
        .shadow(color: AppColors.ink.opacity(0.04), radius: 1, y: 1)
        .shadow(color: AppColors.ink.opacity(0.04), radius: 16, y: 4)
    }

    private func supportiveCopy(for progress: Double) -> AttributedString {
        if progress >= 0.75 {
            return makeAttributed(prefix: "You're building ", italic: "real momentum.", suffix: "")
        } else if progress >= 0.45 {
            return makeAttributed(prefix: "You're holding a ", italic: "steady base.", suffix: "")
        } else {
            return makeAttributed(prefix: "Small progress ", italic: "still counts.", suffix: "")
        }
    }

    private func secondaryCopy(for progress: Double) -> String {
        if progress >= 0.75 {
            return "Keep the gentle pressure on the small things."
        } else if progress >= 0.45 {
            return "One small action moves today forward."
        } else {
            return "Pick one focused action and start there."
        }
    }

    private func makeAttributed(prefix: String, italic: String, suffix: String) -> AttributedString {
        var attr = AttributedString(prefix)
        var ital = AttributedString(italic)
        ital.font = .serif(20).italic()
        attr.append(ital)
        if !suffix.isEmpty {
            attr.append(AttributedString(suffix))
        }
        return attr
    }

    // MARK: - Today's plan
    private var todaysPlan: some View {
        let items = todayPlanItems
        let groups = groupedTodayPlan
        let completed = items.filter(\.isDone).count
        let total = items.count

        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("Today's plan")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppColors.ink)
                Spacer()
                if total > 0 {
                    Text("\(completed) of \(total) done")
                        .font(.system(size: 11))
                        .foregroundStyle(AppColors.ink3)
                }
            }
            .padding(.horizontal, 4)

            if items.isEmpty {
                emptyPlanCard
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(Array(groups.enumerated()), id: \.offset) { _, group in
                        groupSection(tag: group.tag, items: group.items)
                    }
                }
            }

            NavigationLink {
                HabitsListView()
            } label: {
                HStack(spacing: 4) {
                    Text("Manage habits")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(AppColors.ink2)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(AppColors.ink3)
                }
                .padding(.horizontal, 4)
            }
            .buttonStyle(.plain)
        }
    }

    private var emptyPlanCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(activeGoals.prefix(3).enumerated()), id: \.element.id) { index, goal in
                focusRow(
                    title: suggestedActions[goal.id] ?? "Finding a small step...",
                    category: goal.category,
                    done: false,
                    isLast: index == min(2, activeGoals.count - 1),
                    trigger: goal.habitStackTrigger,
                    timeLabel: nil
                )
            }
        }
        .premiumCard()
    }

    @ViewBuilder
    private func groupSection(tag: String?, items: [TodayPlanItem]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if let tag, !tag.isEmpty {
                Eyebrow(text: tag)
                    .padding(.leading, 4)
            }
            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    planItemRow(item: item, isLast: index == items.count - 1)
                }
            }
            .premiumCard()
        }
    }

    @ViewBuilder
    private func planItemRow(item: TodayPlanItem, isLast: Bool) -> some View {
        switch item.kind {
        case .habit(let habit, _):
            Button {
                togglePlanHabit(habit, completed: item.isDone)
            } label: {
                focusRow(
                    title: habit.title,
                    category: habit.category,
                    done: item.isDone,
                    isLast: isLast,
                    trigger: nil,
                    timeLabel: habit.formattedTime()
                )
            }
            .buttonStyle(.plain)
        case .action(let action):
            Button {
                toggle(action)
            } label: {
                let goalForAction = goals.first { $0.id == action.linkedGoalId }
                focusRow(
                    title: action.title,
                    category: action.category,
                    done: action.isCompleted,
                    isLast: isLast,
                    trigger: goalForAction?.habitStackTrigger,
                    timeLabel: nil
                )
            }
            .buttonStyle(.plain)
            .disabled(action.isCompleted)
        }
    }

    private func focusRow(title: String, category: GoalCategory, done: Bool, isLast: Bool, trigger: String? = nil, timeLabel: String? = nil) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .stroke(done ? Color.clear : category.accentColor, lineWidth: 1.5)
                    Circle()
                        .fill(done ? category.accentColor : .clear)
                    if done {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                .frame(width: 22, height: 22)

                VStack(alignment: .leading, spacing: 2) {
                    if let timeLabel {
                        Eyebrow(text: timeLabel, color: category.accentColor)
                    }
                    let displayText = trigger != nil && !trigger!.isEmpty
                        ? "When \(trigger!), I will \(title.lowercased())"
                        : title

                    Text(displayText)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(done ? AppColors.ink3 : AppColors.ink)
                        .strikethrough(done, color: AppColors.ink.opacity(0.25))
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Eyebrow(text: category.title, color: category.accentColor)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)

            if !isLast {
                Rectangle()
                    .fill(AppColors.lineSoft)
                    .frame(height: 1)
                    .padding(.horizontal, 18)
            }
        }
    }

    // MARK: - Quick check-ins
    private var quickCheckIns: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Quick check-in")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppColors.ink)
                .padding(.horizontal, 4)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                NavigationLink {
                    DailyCheckInView(initialCategory: .health, initialLogType: .weight)
                } label: {
                    quickButton(title: "Log weight", symbol: "scalemass", category: .health)
                }
                .buttonStyle(.plain)

                NavigationLink {
                    DailyCheckInView(initialCategory: .money, initialLogType: .savings)
                } label: {
                    quickButton(title: "Add savings", symbol: "banknote", category: .money)
                }
                .buttonStyle(.plain)

                NavigationLink {
                    DailyCheckInView(initialCategory: .mind, initialLogType: .mood)
                } label: {
                    quickButton(title: "Mood check", symbol: "face.smiling", category: .mind)
                }
                .buttonStyle(.plain)

                Button {
                    completeFirstAction()
                } label: {
                    quickButton(title: "Complete action", symbol: "checkmark", category: .health)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func quickButton(title: String, symbol: String, category: GoalCategory) -> some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(category.softColor)
                .frame(width: 32, height: 32)
                .overlay(
                    Image(systemName: symbol)
                        .font(.system(size: 15, weight: .regular))
                        .foregroundStyle(category.accentColor)
                )

            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppColors.ink)
                .lineLimit(1)

            Spacer(minLength: 0)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppColors.paper)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(AppColors.lineSoft, lineWidth: 1)
        )
    }

    // MARK: - Actions
    private func toggle(_ action: DailyAction) {
        action.isCompleted = true
        Haptics.success()
        try? modelContext.save()
    }

    private func togglePlanHabit(_ habit: Habit, completed: Bool) {
        Haptics.success()
        if completed {
            try? HabitCompletionService.markUndone(habit, in: modelContext)
        } else {
            _ = try? HabitCompletionService.markDone(habit, in: modelContext)
        }
    }

    private func completeFirstAction() {
        let firstHabitItem = todayPlanItems.first { item in
            if case .habit(_, let completion) = item.kind { return !(completion?.isCompleted ?? false) }
            return false
        }
        if let firstHabitItem, case .habit(let habit, _) = firstHabitItem.kind {
            togglePlanHabit(habit, completed: false)
            return
        }

        let firstActionItem = todayPlanItems.first { item in
            if case .action(let action) = item.kind { return !action.isCompleted }
            return false
        }
        if let firstActionItem, case .action(let action) = firstActionItem.kind {
            toggle(action)
        }
    }
}
