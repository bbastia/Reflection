import XCTest
import SwiftData
@testable import LifeCompass

final class ProgressEngineTests: XCTestCase {
    func testIncreasingGoalProgress() {
        let goal = Goal(
            title: "Save ₹30,000",
            category: .money,
            goalType: .money,
            currentValue: 12_000,
            targetValue: 30_000,
            startValue: 0,
            unit: "₹",
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 30)
        )

        XCTAssertEqual(ProgressEngine.outcomeProgress(for: goal), 0.4, accuracy: 0.001)
    }

    func testDecreasingGoalProgress() {
        let goal = Goal(
            title: "Reach 70 kg",
            category: .health,
            goalType: .weight,
            currentValue: 75,
            targetValue: 70,
            startValue: 80,
            unit: "kg",
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 90)
        )

        XCTAssertEqual(ProgressEngine.outcomeProgress(for: goal), 0.5, accuracy: 0.001)
    }

    func testTimelineAndStatusRules() {
        let now = Date()
        let goal = Goal(
            title: "Meditate 20 days",
            category: .mind,
            goalType: .consistency,
            currentValue: 4,
            targetValue: 20,
            startValue: 0,
            unit: "days",
            startDate: Calendar.current.date(byAdding: .day, value: -5, to: now)!,
            deadline: Calendar.current.date(byAdding: .day, value: 15, to: now)!
        )

        let snapshot = ProgressEngine.snapshot(for: goal, now: now)

        XCTAssertEqual(snapshot.outcomeProgress, 0.2, accuracy: 0.001)
        XCTAssertEqual(snapshot.timelineProgress, 0.25, accuracy: 0.001)
        XCTAssertEqual(snapshot.status, .onTrack)
    }

    func testCategoryProgressAveragesActiveGoals() {
        let first = Goal(
            title: "Save ₹30,000",
            category: .money,
            goalType: .money,
            currentValue: 12_000,
            targetValue: 30_000,
            startValue: 0,
            unit: "₹",
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 30)
        )
        let second = Goal(
            title: "Invest ₹10,000",
            category: .money,
            goalType: .money,
            currentValue: 5_000,
            targetValue: 10_000,
            startValue: 0,
            unit: "₹",
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 30)
        )

        XCTAssertEqual(
            ProgressEngine.categoryProgress(category: .money, goals: [first, second]),
            0.45,
            accuracy: 0.001
        )
    }

    func testParentGoalRollsUpChildProgress() {
        let parent = Goal(
            title: "Build a strong health foundation",
            category: .health,
            goalType: .numeric,
            currentValue: 0,
            targetValue: 1,
            startValue: 0,
            unit: "",
            level: .yearly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 365)
        )
        let firstChild = Goal(
            title: "Reach 70 kg",
            category: .health,
            goalType: .weight,
            currentValue: 75,
            targetValue: 70,
            startValue: 80,
            unit: "kg",
            parentGoalId: parent.id,
            level: .quarterly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 90)
        )
        let secondChild = Goal(
            title: "Workout 20 days",
            category: .health,
            goalType: .consistency,
            currentValue: 15,
            targetValue: 20,
            startValue: 0,
            unit: "days",
            parentGoalId: parent.id,
            level: .monthly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 30)
        )

        let progress = ProgressEngine.rollupProgress(
            for: parent,
            in: [parent, firstChild, secondChild]
        )

        XCTAssertEqual(progress, 0.625, accuracy: 0.001)
    }

    func testCompletedChildrenCountAsCompleteInParentRollup() {
        let parent = Goal(
            title: "Build a strong health foundation",
            category: .health,
            goalType: .numeric,
            currentValue: 0,
            targetValue: 1,
            startValue: 0,
            unit: "",
            level: .yearly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 365)
        )
        let completedChild = Goal(
            title: "Finish first month",
            category: .health,
            goalType: .numeric,
            currentValue: 0,
            targetValue: 1,
            startValue: 0,
            unit: "",
            parentGoalId: parent.id,
            level: .monthly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 30),
            isCompleted: true
        )
        let activeChild = Goal(
            title: "Reach 70 kg",
            category: .health,
            goalType: .weight,
            currentValue: 75,
            targetValue: 70,
            startValue: 80,
            unit: "kg",
            parentGoalId: parent.id,
            level: .quarterly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 90)
        )

        XCTAssertEqual(
            ProgressEngine.rollupProgress(for: parent, in: [parent, completedChild, activeChild]),
            0.75,
            accuracy: 0.001
        )
    }

    func testNestedGoalRollupUsesDescendantsRecursively() {
        let yearly = Goal(
            title: "Improve health this year",
            category: .health,
            goalType: .numeric,
            currentValue: 0,
            targetValue: 1,
            startValue: 0,
            unit: "",
            level: .yearly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 365)
        )
        let quarterly = Goal(
            title: "Q1 body composition",
            category: .health,
            goalType: .numeric,
            currentValue: 0,
            targetValue: 1,
            startValue: 0,
            unit: "",
            parentGoalId: yearly.id,
            level: .quarterly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 90)
        )
        let weekly = Goal(
            title: "Train 4 times",
            category: .health,
            goalType: .consistency,
            currentValue: 2,
            targetValue: 4,
            startValue: 0,
            unit: "days",
            parentGoalId: quarterly.id,
            level: .weekly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 7)
        )

        XCTAssertEqual(
            ProgressEngine.rollupProgress(for: yearly, in: [yearly, quarterly, weekly]),
            0.5,
            accuracy: 0.001
        )
    }

    func testCategoryProgressCountsRootGoalsOnlyToAvoidDoubleCountingChildren() {
        let parent = Goal(
            title: "Health year",
            category: .health,
            goalType: .numeric,
            currentValue: 0,
            targetValue: 1,
            startValue: 0,
            unit: "",
            level: .yearly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 365)
        )
        let child = Goal(
            title: "Reach 70 kg",
            category: .health,
            goalType: .weight,
            currentValue: 75,
            targetValue: 70,
            startValue: 80,
            unit: "kg",
            parentGoalId: parent.id,
            level: .quarterly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 90)
        )

        XCTAssertEqual(
            ProgressEngine.categoryProgress(category: .health, goals: [parent, child]),
            0.5,
            accuracy: 0.001
        )
    }

    func testHierarchyHelpersReturnAncestorsAndChildren() {
        let yearly = Goal(
            title: "Health year",
            category: .health,
            goalType: .numeric,
            currentValue: 0,
            targetValue: 1,
            startValue: 0,
            unit: "",
            level: .yearly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 365)
        )
        let quarterly = Goal(
            title: "Q1 health",
            category: .health,
            goalType: .numeric,
            currentValue: 0,
            targetValue: 1,
            startValue: 0,
            unit: "",
            parentGoalId: yearly.id,
            level: .quarterly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 90)
        )
        let weekly = Goal(
            title: "This week",
            category: .health,
            goalType: .consistency,
            currentValue: 3,
            targetValue: 5,
            startValue: 0,
            unit: "days",
            parentGoalId: quarterly.id,
            level: .weekly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 7)
        )

        let goals = [yearly, quarterly, weekly]

        XCTAssertEqual(ProgressEngine.childGoals(of: yearly, in: goals).map(\.id), [quarterly.id])
        XCTAssertEqual(ProgressEngine.ancestors(of: weekly, in: goals).map(\.id), [yearly.id, quarterly.id])
        XCTAssertEqual(ProgressEngine.descendantIDs(of: yearly, in: goals), Set([quarterly.id, weekly.id]))
    }

    func testDescendantLookupStopsWhenHierarchyContainsCycle() {
        let first = Goal(
            title: "First",
            category: .health,
            goalType: .numeric,
            currentValue: 0,
            targetValue: 1,
            startValue: 0,
            unit: "",
            level: .yearly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 365)
        )
        let second = Goal(
            title: "Second",
            category: .health,
            goalType: .numeric,
            currentValue: 0,
            targetValue: 1,
            startValue: 0,
            unit: "",
            parentGoalId: first.id,
            level: .quarterly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 90)
        )
        first.parentGoalId = second.id

        XCTAssertEqual(ProgressEngine.descendantIDs(of: first, in: [first, second]), Set([second.id]))
        XCTAssertEqual(ProgressEngine.rollupProgress(for: first, in: [first, second]), 0)
    }

    func testLegacyGoalWithoutPersistedLevelUsesMonthlyFallback() {
        let goal = Goal(
            title: "Legacy goal",
            category: .health,
            goalType: .numeric,
            currentValue: 1,
            targetValue: 2,
            startValue: 0,
            unit: "",
            level: .yearly,
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 30)
        )
        goal.level = nil

        XCTAssertEqual(goal.resolvedLevel, .monthly)
        XCTAssertEqual(ProgressEngine.rollupProgress(for: goal, in: [goal]), 0.5, accuracy: 0.001)
    }

    @MainActor
    func testSampleDataSeedsMVPGoals() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext

        SampleDataService.seedIfNeeded(in: context)

        let goals = try context.fetch(FetchDescriptor<Goal>())
        XCTAssertGreaterThanOrEqual(goals.count, 6)
        XCTAssertTrue(goals.contains(where: { $0.resolvedLevel == .yearly && $0.parentGoalId == nil }))
        XCTAssertTrue(goals.contains(where: { $0.category == .health && $0.goalType == .weight && $0.parentGoalId != nil }))
        XCTAssertTrue(goals.contains(where: { $0.category == .money && $0.goalType == .money && $0.parentGoalId != nil }))
        XCTAssertTrue(goals.contains(where: { $0.category == .mind && $0.goalType == .mood && $0.parentGoalId != nil }))
    }

    @MainActor
    func testCheckInUpdatesWeightGoal() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let goal = Goal(
            title: "Reach 70 kg",
            category: .health,
            goalType: .weight,
            currentValue: 80,
            targetValue: 70,
            startValue: 80,
            unit: "kg",
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 90)
        )
        context.insert(goal)

        try CheckInService.saveLog(
            category: .health,
            logType: .weight,
            value: 75,
            note: "",
            linkedGoal: goal,
            in: context
        )

        XCTAssertEqual(goal.currentValue, 75)
        XCTAssertEqual(ProgressEngine.outcomeProgress(for: goal), 0.5, accuracy: 0.001)
    }

    @MainActor
    func testCheckInAddsSavingsToMoneyGoal() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let goal = Goal(
            title: "Save ₹30,000",
            category: .money,
            goalType: .money,
            currentValue: 12_000,
            targetValue: 30_000,
            startValue: 0,
            unit: "₹",
            deadline: Date().addingTimeInterval(60 * 60 * 24 * 30)
        )
        context.insert(goal)

        try CheckInService.saveLog(
            category: .money,
            logType: .savings,
            value: 500,
            note: "",
            linkedGoal: goal,
            in: context
        )

        XCTAssertEqual(goal.currentValue, 12_500)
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
