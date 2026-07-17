import SwiftData
import SwiftUI

struct HabitDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let habit: Habit

    @Query(sort: \HabitCompletion.date, order: .reverse) private var allCompletions: [HabitCompletion]
    @Query(sort: \Goal.createdAt, order: .reverse) private var goals: [Goal]

    @State private var showDeleteConfirm = false
    @State private var showEdit = false

    private var habitCompletions: [HabitCompletion] {
        allCompletions.filter { $0.habitId == habit.id }
    }

    private var linkedGoal: Goal? {
        guard let id = habit.linkedGoalId else { return nil }
        return goals.first { $0.id == id }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                appBar
                heroCard
                heatmapSection
                historyCard
                if let goal = linkedGoal {
                    linkedGoalCard(goal)
                }
            }
            .padding(.bottom, 30)
        }
        .scrollIndicators(.hidden)
        .navigationBarHidden(true)
        .screenBackground()
        .alert("Delete habit?", isPresented: $showDeleteConfirm) {
            Button("Delete", role: .destructive) { deleteHabit() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes the habit and its history. Reminders for it will be canceled.")
        }
        .sheet(isPresented: $showEdit) {
            NavigationStack {
                CreateEditHabitView(habit: habit)
            }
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
                    .font(.system(size: 17))
                    .foregroundStyle(AppColors.ink)
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)

            VStack(spacing: 2) {
                Eyebrow(text: habit.category.title, color: habit.category.accentColor)
                Text(habit.title)
                    .font(.serif(20))
                    .tracking(-0.1)
                    .foregroundStyle(AppColors.ink)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)

            HStack(spacing: 4) {
                Button {
                    Haptics.softTap()
                    showEdit = true
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 15))
                        .foregroundStyle(AppColors.ink)
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.plain)

                Button {
                    Haptics.softTap()
                    showDeleteConfirm = true
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14))
                        .foregroundStyle(AppColors.health)
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }

    // MARK: - Hero
    private var heroCard: some View {
        let calendar = Calendar.current
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        let weekly = HabitCompletionService.weeklyStats(
            for: [habit],
            completions: habitCompletions,
            weekStart: weekStart
        )

        return VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 18) {
                ProgressRingView(
                    progress: weekly.percent,
                    size: 110,
                    lineWidth: 7,
                    accent: habit.category.accentColor,
                    title: "This week"
                )

                VStack(alignment: .leading, spacing: 6) {
                    Eyebrow(text: weeklyEyebrow, color: habit.category.accentColor)
                    Text(supportiveCopy(for: weekly.percent))
                        .font(.serif(18))
                        .tracking(-0.1)
                        .foregroundStyle(AppColors.ink)
                        .lineSpacing(2)
                    Text(scheduleSummary)
                        .font(.system(size: 12))
                        .foregroundStyle(AppColors.ink2)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(20)
        .premiumCard(elevated: true)
        .padding(.horizontal, 18)
    }

    private var weeklyEyebrow: String { habit.routineTag?.uppercased() ?? "Habit" }

    private func supportiveCopy(for progress: Double) -> AttributedString {
        var attr = AttributedString("")
        if progress >= 0.85 {
            attr = AttributedString("You're holding this ")
            var italic = AttributedString("beautifully")
            italic.font = .serif(18).italic()
            attr.append(italic)
            attr.append(AttributedString("."))
        } else if progress >= 0.45 {
            attr = AttributedString("Steady, ")
            var italic = AttributedString("small")
            italic.font = .serif(18).italic()
            attr.append(italic)
            attr.append(AttributedString(" momentum."))
        } else {
            attr = AttributedString("Pick this back up ")
            var italic = AttributedString("today")
            italic.font = .serif(18).italic()
            attr.append(italic)
            attr.append(AttributedString("."))
        }
        return attr
    }

    private var scheduleSummary: String {
        let days = (1...7).compactMap { weekday -> String? in
            guard habit.isScheduled(on: weekday) else { return nil }
            return shortWeekday(weekday)
        }
        let dayPart: String
        switch days.count {
        case 7: dayPart = "Every day"
        case 5 where habit.weekdayMask == 0b0111110: dayPart = "Weekdays"
        case 2 where habit.weekdayMask == 0b1000001: dayPart = "Weekends"
        default: dayPart = days.joined(separator: " · ")
        }
        return "\(habit.formattedTime()) · \(dayPart)"
    }

    private func shortWeekday(_ weekday: Int) -> String {
        let names = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        return names[(weekday - 1).clamped(min: 0, max: 6)]
    }

    // MARK: - Heatmap
    private var heatmapSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("This month")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.ink)
                Spacer()
                Text(monthLabel)
                    .font(.system(size: 11))
                    .foregroundStyle(AppColors.ink3)
            }
            .padding(.horizontal, 4)

            HabitHeatmapView(
                cells: HabitCompletionService.heatmap(for: habit, completions: habitCompletions, month: .now),
                accent: habit.category.accentColor
            )
            .padding(18)
            .premiumCard()
        }
        .padding(.horizontal, 18)
    }

    private var monthLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: .now)
    }

    // MARK: - History
    private var historyCard: some View {
        let recent = recentCompletions
        return VStack(alignment: .leading, spacing: 10) {
            Text("Recent")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppColors.ink)
                .padding(.horizontal, 4)

            if recent.isEmpty {
                Text("No history yet — once you check off this habit, it'll show up here.")
                    .font(.system(size: 12.5))
                    .foregroundStyle(AppColors.ink2)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .premiumCard()
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(recent.enumerated()), id: \.element.id) { index, completion in
                        historyRow(for: completion, isLast: index == recent.count - 1)
                    }
                }
                .premiumCard()
            }
        }
        .padding(.horizontal, 18)
    }

    private func historyRow(for completion: HabitCompletion, isLast: Bool) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .stroke(completion.isCompleted ? Color.clear : AppColors.line, lineWidth: 1.5)
                    Circle()
                        .fill(completion.isCompleted ? habit.category.accentColor : .clear)
                    if completion.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                .frame(width: 20, height: 20)

                VStack(alignment: .leading, spacing: 2) {
                    Text(formattedDate(completion.date))
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(AppColors.ink)
                    Text(completion.isCompleted ? "Done" : "Missed")
                        .font(.system(size: 11))
                        .foregroundStyle(AppColors.ink3)
                }

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            if !isLast {
                Rectangle()
                    .fill(AppColors.lineSoft)
                    .frame(height: 1)
                    .padding(.horizontal, 16)
            }
        }
    }

    private var recentCompletions: [HabitCompletion] {
        Array(habitCompletions.prefix(14))
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        return formatter.string(from: date)
    }

    // MARK: - Linked goal
    private func linkedGoalCard(_ goal: Goal) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Linked goal")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppColors.ink)
                .padding(.horizontal, 4)

            NavigationLink {
                GoalDetailView(goal: goal)
            } label: {
                HStack(spacing: 14) {
                    CategoryIconBadge(category: goal.category)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(goal.title)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(AppColors.ink)
                            .lineLimit(2)
                        Text("\(goal.category.title) · \(goal.resolvedLevel.title)")
                            .font(.system(size: 11.5))
                            .foregroundStyle(AppColors.ink2)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11))
                        .foregroundStyle(AppColors.ink3)
                }
                .padding(14)
                .premiumCard()
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
    }

    // MARK: - Delete
    private func deleteHabit() {
        NotificationService.cancel(habit)
        modelContext.delete(habit)
        try? modelContext.save()
        Haptics.success()
        dismiss()
    }
}

// MARK: - HabitHeatmapView

struct HabitHeatmapView: View {
    let cells: [HeatmapCell]
    let accent: Color

    var body: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
        let leadingEmpty = leadingEmptyCells()

        LazyVGrid(columns: columns, spacing: 6) {
            ForEach(0..<leadingEmpty, id: \.self) { _ in
                Color.clear.aspectRatio(1, contentMode: .fit)
            }
            ForEach(cells) { cell in
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(color(for: cell))
                    .aspectRatio(1, contentMode: .fit)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .strokeBorder(cell.isToday ? AppColors.ink : .clear, lineWidth: 1.5)
                    )
            }
        }
    }

    private func leadingEmptyCells() -> Int {
        guard let first = cells.first else { return 0 }
        let weekday = Calendar.current.component(.weekday, from: first.date)
        return weekday - 1
    }

    private func color(for cell: HeatmapCell) -> Color {
        switch cell.intensity {
        case 2: return accent.opacity(0.90)
        case 1: return accent.opacity(0.20)
        default: return AppColors.ink.opacity(0.04)
        }
    }
}

private extension Int {
    func clamped(min: Int, max: Int) -> Int {
        Swift.min(Swift.max(self, min), max)
    }
}
