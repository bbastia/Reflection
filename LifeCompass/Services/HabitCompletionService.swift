import Foundation
import SwiftData

struct WeeklyHabitStats {
    let scheduled: Int
    let completed: Int

    var percent: Double {
        scheduled == 0 ? 0 : Double(completed) / Double(scheduled)
    }
}

struct RoutineSummary: Identifiable {
    let id: String
    let tag: String?
    let habitCount: Int
    let weekly: WeeklyHabitStats

    var displayName: String { tag ?? "Untagged" }
}

struct HeatmapCell: Identifiable {
    let id: Date
    let date: Date
    let wasScheduled: Bool
    let wasCompleted: Bool
    let isToday: Bool

    var intensity: Int {
        if !wasScheduled { return 0 }
        return wasCompleted ? 2 : 1
    }
}

struct TodayPlanItem: Identifiable {
    enum Kind {
        case habit(Habit, HabitCompletion?)
        case action(DailyAction)
    }

    let id: UUID
    let kind: Kind
    let sortMinutes: Int
    let routineTag: String?

    var isDone: Bool {
        switch kind {
        case .habit(_, let completion): return completion?.isCompleted ?? false
        case .action(let action): return action.isCompleted
        }
    }

    var title: String {
        switch kind {
        case .habit(let habit, _): return habit.title
        case .action(let action): return action.title
        }
    }

    var category: GoalCategory {
        switch kind {
        case .habit(let habit, _): return habit.category
        case .action(let action): return action.category
        }
    }
}

enum HabitCompletionService {
    static let logNotePrefix = "habit:"

    // MARK: - Mutators

    @MainActor
    @discardableResult
    static func todayCompletion(for habit: Habit, on date: Date = .now, in context: ModelContext) throws -> HabitCompletion {
        try completion(for: habit, on: date, in: context) ?? createCompletion(for: habit, on: date, in: context)
    }

    @MainActor
    @discardableResult
    static func markDone(_ habit: Habit, on date: Date = .now, in context: ModelContext) throws -> HabitCompletion {
        let completion = try todayCompletion(for: habit, on: date, in: context)
        guard !completion.isCompleted else { return completion }

        completion.isCompleted = true
        completion.completedAt = .now

        if let goal = linkedGoal(for: habit, in: context) {
            let log = DailyLog(
                date: date,
                category: habit.category,
                logType: derivedLogType(for: habit),
                value: 1,
                unit: "done",
                note: "\(logNotePrefix)\(habit.id.uuidString)",
                linkedGoalId: goal.id
            )
            context.insert(log)

            if goal.goalType == .consistency {
                goal.currentValue += 1
                goal.updatedAt = .now
            }
        }

        try context.save()
        return completion
    }

    @MainActor
    static func markUndone(_ habit: Habit, on date: Date = .now, in context: ModelContext) throws {
        guard let completion = try completion(for: habit, on: date, in: context), completion.isCompleted else { return }

        completion.isCompleted = false
        completion.completedAt = nil

        if let goal = linkedGoal(for: habit, in: context) {
            let dayStart = Calendar.current.startOfDay(for: date)
            let note = "\(logNotePrefix)\(habit.id.uuidString)"
            let linkedGoalId = habit.linkedGoalId
            let logDescriptor = FetchDescriptor<DailyLog>(predicate: #Predicate<DailyLog> { log in
                log.note == note && log.linkedGoalId == linkedGoalId
            })
            let matchingLogs = (try? context.fetch(logDescriptor)) ?? []
            for log in matchingLogs where Calendar.current.isDate(log.date, inSameDayAs: dayStart) {
                context.delete(log)
            }

            if goal.goalType == .consistency {
                goal.currentValue = max(0, goal.currentValue - 1)
                goal.updatedAt = .now
            }
        }

        try context.save()
    }

    // MARK: - Pure derivations

    static func weeklyStats(
        for habits: [Habit],
        completions: [HabitCompletion],
        weekStart: Date,
        calendar: Calendar = .current
    ) -> WeeklyHabitStats {
        let active = habits.filter { !$0.isArchived }
        guard !active.isEmpty else { return WeeklyHabitStats(scheduled: 0, completed: 0) }

        let days = (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: weekStart) }

        var scheduled = 0
        var completed = 0

        for day in days {
            let weekday = calendar.component(.weekday, from: day)
            for habit in active where habit.isScheduled(on: weekday) {
                scheduled += 1
                if completions.contains(where: { $0.habitId == habit.id && $0.isCompleted && calendar.isDate($0.date, inSameDayAs: day) }) {
                    completed += 1
                }
            }
        }

        return WeeklyHabitStats(scheduled: scheduled, completed: completed)
    }

    static func routineSummaries(
        habits: [Habit],
        completions: [HabitCompletion],
        weekStart: Date,
        calendar: Calendar = .current
    ) -> [RoutineSummary] {
        let active = habits.filter { !$0.isArchived }
        let groups = Dictionary(grouping: active) { habit -> String? in
            let tag = habit.routineTag?.trimmingCharacters(in: .whitespacesAndNewlines)
            return (tag?.isEmpty ?? true) ? nil : tag
        }

        let summaries = groups.map { tag, habitsInGroup -> RoutineSummary in
            let weekly = weeklyStats(for: habitsInGroup, completions: completions, weekStart: weekStart, calendar: calendar)
            return RoutineSummary(
                id: tag ?? "__untagged__",
                tag: tag,
                habitCount: habitsInGroup.count,
                weekly: weekly
            )
        }

        return summaries.sorted { lhs, rhs in
            if lhs.tag == nil { return false }
            if rhs.tag == nil { return true }
            return (lhs.tag ?? "") < (rhs.tag ?? "")
        }
    }

    static func heatmap(
        for habit: Habit,
        completions: [HabitCompletion],
        month: Date,
        calendar: Calendar = .current
    ) -> [HeatmapCell] {
        guard let interval = calendar.dateInterval(of: .month, for: month) else { return [] }

        let dayCount = calendar.dateComponents([.day], from: interval.start, to: interval.end).day ?? 0
        let today = calendar.startOfDay(for: .now)

        let habitCompletions = completions.filter { $0.habitId == habit.id }

        return (0..<dayCount).compactMap { offset -> HeatmapCell? in
            guard let day = calendar.date(byAdding: .day, value: offset, to: interval.start) else { return nil }
            let dayStart = calendar.startOfDay(for: day)
            let weekday = calendar.component(.weekday, from: dayStart)

            let wasScheduled = habit.isScheduled(on: weekday) && dayStart >= calendar.startOfDay(for: habit.createdAt)
            let wasCompleted = habitCompletions.contains { $0.isCompleted && calendar.isDate($0.date, inSameDayAs: dayStart) }

            return HeatmapCell(
                id: dayStart,
                date: dayStart,
                wasScheduled: wasScheduled,
                wasCompleted: wasCompleted,
                isToday: calendar.isDate(dayStart, inSameDayAs: today)
            )
        }
    }

    static func todayPlan(
        habits: [Habit],
        completions: [HabitCompletion],
        actions: [DailyAction],
        now: Date = .now,
        calendar: Calendar = .current
    ) -> [TodayPlanItem] {
        let weekday = calendar.component(.weekday, from: now)
        let dayStart = calendar.startOfDay(for: now)

        let scheduledHabits = habits.filter { !$0.isArchived && $0.isScheduled(on: weekday) }
        let todayActions = actions.filter { calendar.isDate($0.date, inSameDayAs: dayStart) }

        let habitItems: [TodayPlanItem] = scheduledHabits.map { habit in
            let completion = completions.first { $0.habitId == habit.id && calendar.isDate($0.date, inSameDayAs: dayStart) }
            return TodayPlanItem(
                id: habit.id,
                kind: .habit(habit, completion),
                sortMinutes: habit.scheduledTimeMinutes,
                routineTag: habit.routineTag?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
            )
        }

        let actionItems: [TodayPlanItem] = todayActions.map { action in
            TodayPlanItem(
                id: action.id,
                kind: .action(action),
                sortMinutes: 12 * 60,
                routineTag: nil
            )
        }

        return (habitItems + actionItems).sorted { lhs, rhs in
            if lhs.sortMinutes != rhs.sortMinutes { return lhs.sortMinutes < rhs.sortMinutes }
            return lhs.title < rhs.title
        }
    }

    static func groupedTodayPlan(_ items: [TodayPlanItem]) -> [(tag: String?, items: [TodayPlanItem])] {
        var seenOrder: [String?] = []
        var bucket: [String?: [TodayPlanItem]] = [:]

        for item in items {
            let key = item.routineTag
            if bucket[key] == nil { seenOrder.append(key) }
            bucket[key, default: []].append(item)
        }

        return seenOrder.map { ($0, bucket[$0] ?? []) }
    }
}

private extension HabitCompletionService {
    @MainActor
    static func completion(for habit: Habit, on date: Date, in context: ModelContext) throws -> HabitCompletion? {
        let habitId = habit.id
        let dayStart = Calendar.current.startOfDay(for: date)
        let descriptor = FetchDescriptor<HabitCompletion>(predicate: #Predicate { c in
            c.habitId == habitId
        })
        let completions = try context.fetch(descriptor)
        return completions.first { Calendar.current.isDate($0.date, inSameDayAs: dayStart) }
    }

    @MainActor
    static func createCompletion(for habit: Habit, on date: Date, in context: ModelContext) -> HabitCompletion {
        let completion = HabitCompletion(habit: habit, habitId: habit.id, date: date)
        context.insert(completion)
        return completion
    }

    @MainActor
    static func linkedGoal(for habit: Habit, in context: ModelContext) -> Goal? {
        guard let linkedId = habit.linkedGoalId else { return nil }
        let descriptor = FetchDescriptor<Goal>(predicate: #Predicate { g in g.id == linkedId })
        return (try? context.fetch(descriptor))?.first
    }

    static func derivedLogType(for habit: Habit) -> LogType {
        switch habit.category {
        case .health: return .workout
        case .money: return .custom
        case .mind: return .meditation
        case .growth: return .custom
        case .relationships: return .socialConnection
        }
    }
}

private extension String {
    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}
