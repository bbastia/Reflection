import XCTest
import SwiftData
@testable import LifeCompass

final class HabitCompletionServiceTests: XCTestCase {

    // MARK: - weeklyStats

    func testWeeklyStatsCountsScheduledAndCompleted() {
        let calendar = Calendar(identifier: .gregorian)
        let weekStart = referenceMonday(calendar: calendar)

        let dailyHabit = Habit(
            title: "Meditate",
            category: .mind,
            scheduledTimeMinutes: 7 * 60,
            weekdayMask: Habit.allDaysMask,
            createdAt: calendar.date(byAdding: .day, value: -30, to: weekStart)!
        )

        let weekdayHabit = Habit(
            title: "Workout",
            category: .health,
            scheduledTimeMinutes: 18 * 60,
            weekdayMask: 0b0111110,
            createdAt: calendar.date(byAdding: .day, value: -30, to: weekStart)!
        )

        let monday = calendar.date(byAdding: .day, value: 0, to: weekStart)!
        let tuesday = calendar.date(byAdding: .day, value: 1, to: weekStart)!

        let completions: [HabitCompletion] = [
            HabitCompletion(habitId: dailyHabit.id, date: monday, isCompleted: true),
            HabitCompletion(habitId: dailyHabit.id, date: tuesday, isCompleted: true),
            HabitCompletion(habitId: weekdayHabit.id, date: monday, isCompleted: true)
        ]

        let stats = HabitCompletionService.weeklyStats(
            for: [dailyHabit, weekdayHabit],
            completions: completions,
            weekStart: weekStart,
            calendar: calendar
        )

        // dailyHabit: 7 scheduled days, 2 completed
        // weekdayHabit: 5 scheduled days, 1 completed
        XCTAssertEqual(stats.scheduled, 12)
        XCTAssertEqual(stats.completed, 3)
        XCTAssertEqual(stats.percent, 3.0 / 12.0, accuracy: 0.001)
    }

    func testWeeklyStatsIgnoresArchivedHabits() {
        let calendar = Calendar(identifier: .gregorian)
        let weekStart = referenceMonday(calendar: calendar)

        let active = Habit(
            title: "Active",
            category: .mind,
            scheduledTimeMinutes: 7 * 60,
            weekdayMask: Habit.allDaysMask,
            createdAt: calendar.date(byAdding: .day, value: -30, to: weekStart)!
        )

        let archived = Habit(
            title: "Archived",
            category: .mind,
            scheduledTimeMinutes: 7 * 60,
            weekdayMask: Habit.allDaysMask,
            isArchived: true,
            createdAt: calendar.date(byAdding: .day, value: -30, to: weekStart)!
        )

        let stats = HabitCompletionService.weeklyStats(
            for: [active, archived],
            completions: [],
            weekStart: weekStart,
            calendar: calendar
        )

        XCTAssertEqual(stats.scheduled, 7)
    }

    func testWeeklyStatsReturnsZeroOnEmpty() {
        let stats = HabitCompletionService.weeklyStats(
            for: [],
            completions: [],
            weekStart: .now
        )

        XCTAssertEqual(stats.scheduled, 0)
        XCTAssertEqual(stats.completed, 0)
        XCTAssertEqual(stats.percent, 0)
    }

    // MARK: - routineSummaries

    func testRoutineSummariesGroupByTag() {
        let calendar = Calendar(identifier: .gregorian)
        let weekStart = referenceMonday(calendar: calendar)

        let morning1 = Habit(
            title: "Meditate",
            category: .mind,
            routineTag: "Morning",
            scheduledTimeMinutes: 7 * 60,
            weekdayMask: Habit.allDaysMask,
            createdAt: calendar.date(byAdding: .day, value: -30, to: weekStart)!
        )
        let morning2 = Habit(
            title: "Workout",
            category: .health,
            routineTag: "Morning",
            scheduledTimeMinutes: 7 * 60,
            weekdayMask: Habit.allDaysMask,
            createdAt: calendar.date(byAdding: .day, value: -30, to: weekStart)!
        )
        let evening = Habit(
            title: "Gratitude",
            category: .mind,
            routineTag: "Evening",
            scheduledTimeMinutes: 21 * 60,
            weekdayMask: Habit.allDaysMask,
            createdAt: calendar.date(byAdding: .day, value: -30, to: weekStart)!
        )
        let untagged = Habit(
            title: "Read",
            category: .growth,
            scheduledTimeMinutes: 20 * 60,
            weekdayMask: Habit.allDaysMask,
            createdAt: calendar.date(byAdding: .day, value: -30, to: weekStart)!
        )

        let summaries = HabitCompletionService.routineSummaries(
            habits: [morning1, morning2, evening, untagged],
            completions: [],
            weekStart: weekStart,
            calendar: calendar
        )

        XCTAssertEqual(summaries.count, 3)

        let morning = summaries.first { $0.tag == "Morning" }
        let untaggedGroup = summaries.first { $0.tag == nil }

        XCTAssertEqual(morning?.habitCount, 2)
        XCTAssertEqual(untaggedGroup?.habitCount, 1)
        XCTAssertEqual(untaggedGroup?.displayName, "Untagged")
    }

    // MARK: - heatmap

    func testHeatmapMarksScheduledMissedAndCompleted() {
        let calendar = Calendar(identifier: .gregorian)
        let month = calendar.date(from: DateComponents(year: 2026, month: 2, day: 15))!
        let interval = calendar.dateInterval(of: .month, for: month)!

        let monWedFriMask = 0b0101010 // Mon=2, Wed=4, Fri=6 (bit positions 1, 3, 5)
        let habit = Habit(
            title: "Workout",
            category: .health,
            scheduledTimeMinutes: 7 * 60,
            weekdayMask: monWedFriMask,
            createdAt: calendar.date(byAdding: .day, value: -60, to: month)!
        )

        let firstMonday = calendar.nextDate(after: interval.start.addingTimeInterval(-1),
                                            matching: DateComponents(weekday: 2),
                                            matchingPolicy: .strict)!
        let completion = HabitCompletion(habitId: habit.id, date: firstMonday, isCompleted: true)

        let cells = HabitCompletionService.heatmap(
            for: habit,
            completions: [completion],
            month: month,
            calendar: calendar
        )

        let mondayCell = cells.first { calendar.isDate($0.date, inSameDayAs: firstMonday) }
        XCTAssertEqual(mondayCell?.intensity, 2)
        XCTAssertTrue(mondayCell?.wasScheduled ?? false)
        XCTAssertTrue(mondayCell?.wasCompleted ?? false)

        let secondMonday = calendar.date(byAdding: .day, value: 7, to: firstMonday)!
        let secondMondayCell = cells.first { calendar.isDate($0.date, inSameDayAs: secondMonday) }
        XCTAssertEqual(secondMondayCell?.intensity, 1)

        let sunday = calendar.nextDate(after: interval.start.addingTimeInterval(-1),
                                       matching: DateComponents(weekday: 1),
                                       matchingPolicy: .strict)!
        let sundayCell = cells.first { calendar.isDate($0.date, inSameDayAs: sunday) }
        XCTAssertEqual(sundayCell?.intensity, 0)
    }

    func testHeatmapReturnsCorrectDayCounts() {
        let calendar = Calendar(identifier: .gregorian)
        let habit = Habit(
            title: "Test",
            category: .mind,
            scheduledTimeMinutes: 7 * 60,
            weekdayMask: Habit.allDaysMask,
            createdAt: calendar.date(from: DateComponents(year: 2025, month: 1, day: 1))!
        )

        let feb2026 = calendar.date(from: DateComponents(year: 2026, month: 2, day: 15))!
        let feb2024 = calendar.date(from: DateComponents(year: 2024, month: 2, day: 15))!
        let mar2026 = calendar.date(from: DateComponents(year: 2026, month: 3, day: 15))!

        XCTAssertEqual(HabitCompletionService.heatmap(for: habit, completions: [], month: feb2026, calendar: calendar).count, 28)
        XCTAssertEqual(HabitCompletionService.heatmap(for: habit, completions: [], month: feb2024, calendar: calendar).count, 29)
        XCTAssertEqual(HabitCompletionService.heatmap(for: habit, completions: [], month: mar2026, calendar: calendar).count, 31)
    }

    // MARK: - todayPlan

    func testTodayPlanSortsByTime() {
        let calendar = Calendar(identifier: .gregorian)
        let now = calendar.date(from: DateComponents(year: 2026, month: 5, day: 21, hour: 12))!
        let weekday = calendar.component(.weekday, from: now)
        let mask = 1 << (weekday - 1)

        let earlyHabit = Habit(
            title: "Early",
            category: .mind,
            scheduledTimeMinutes: 7 * 60,
            weekdayMask: mask,
            createdAt: now
        )
        let lateHabit = Habit(
            title: "Late",
            category: .mind,
            scheduledTimeMinutes: 21 * 60,
            weekdayMask: mask,
            createdAt: now
        )
        let action = DailyAction(title: "Action", category: .health, date: now)

        let items = HabitCompletionService.todayPlan(
            habits: [lateHabit, earlyHabit],
            completions: [],
            actions: [action],
            now: now,
            calendar: calendar
        )

        XCTAssertEqual(items.count, 3)
        XCTAssertEqual(items[0].title, "Early")
        XCTAssertEqual(items[1].title, "Action")
        XCTAssertEqual(items[2].title, "Late")
    }

    func testTodayPlanFiltersByWeekday() {
        let calendar = Calendar(identifier: .gregorian)
        let wednesday = calendar.date(from: DateComponents(year: 2026, month: 5, day: 20, hour: 9))!
        XCTAssertEqual(calendar.component(.weekday, from: wednesday), 4)

        let weekendOnly = Habit(
            title: "Weekend run",
            category: .health,
            scheduledTimeMinutes: 8 * 60,
            weekdayMask: 0b1000001,
            createdAt: wednesday
        )

        let items = HabitCompletionService.todayPlan(
            habits: [weekendOnly],
            completions: [],
            actions: [],
            now: wednesday,
            calendar: calendar
        )

        XCTAssertTrue(items.isEmpty)
    }

    // MARK: - markDone

    @MainActor
    func testMarkDoneIsIdempotent() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext

        let habit = Habit(
            title: "Meditate",
            category: .mind,
            scheduledTimeMinutes: 7 * 60
        )
        context.insert(habit)

        _ = try HabitCompletionService.markDone(habit, in: context)
        _ = try HabitCompletionService.markDone(habit, in: context)

        let completions = try context.fetch(FetchDescriptor<HabitCompletion>())
        XCTAssertEqual(completions.count, 1)
        XCTAssertTrue(completions.first?.isCompleted ?? false)
    }

    @MainActor
    func testMarkDoneUpdatesLinkedConsistencyGoal() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext

        let goal = Goal(
            title: "Meditate 20 days",
            category: .mind,
            goalType: .consistency,
            currentValue: 4,
            targetValue: 20,
            startValue: 0,
            unit: "days",
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 30)
        )
        context.insert(goal)

        let habit = Habit(
            title: "Meditate",
            category: .mind,
            scheduledTimeMinutes: 7 * 60,
            linkedGoalId: goal.id
        )
        context.insert(habit)

        _ = try HabitCompletionService.markDone(habit, in: context)

        XCTAssertEqual(goal.currentValue, 5)

        let logs = try context.fetch(FetchDescriptor<DailyLog>())
        XCTAssertEqual(logs.count, 1)
        XCTAssertEqual(logs.first?.linkedGoalId, goal.id)
        XCTAssertEqual(logs.first?.value, 1)
    }

    @MainActor
    func testMarkDoneOnHabitWithoutLinkedGoalWritesNoLog() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext

        let habit = Habit(
            title: "Standalone",
            category: .mind,
            scheduledTimeMinutes: 7 * 60
        )
        context.insert(habit)

        _ = try HabitCompletionService.markDone(habit, in: context)

        let logs = try context.fetch(FetchDescriptor<DailyLog>())
        XCTAssertEqual(logs.count, 0)
    }

    @MainActor
    func testMarkUndoneReversesConsistencyAndRemovesLog() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext

        let goal = Goal(
            title: "Meditate 20 days",
            category: .mind,
            goalType: .consistency,
            currentValue: 4,
            targetValue: 20,
            startValue: 0,
            unit: "days",
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 30)
        )
        context.insert(goal)

        let habit = Habit(
            title: "Meditate",
            category: .mind,
            scheduledTimeMinutes: 7 * 60,
            linkedGoalId: goal.id
        )
        context.insert(habit)

        _ = try HabitCompletionService.markDone(habit, in: context)
        XCTAssertEqual(goal.currentValue, 5)
        XCTAssertEqual(try context.fetch(FetchDescriptor<DailyLog>()).count, 1)

        try HabitCompletionService.markUndone(habit, in: context)

        XCTAssertEqual(goal.currentValue, 4)
        XCTAssertEqual(try context.fetch(FetchDescriptor<DailyLog>()).count, 0)
    }

    // MARK: - Helpers

    /// Returns a fixed reference Monday (2026-05-18) for deterministic week math.
    private func referenceMonday(calendar: Calendar) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 5, day: 18))!
    }

    @MainActor
    private func inMemoryContainer() throws -> ModelContainer {
        let schema = Schema([
            Goal.self,
            DailyLog.self,
            DailyAction.self,
            Reflection.self,
            Habit.self,
            HabitCompletion.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
