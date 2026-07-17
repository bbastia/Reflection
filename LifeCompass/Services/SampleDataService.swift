import Foundation
import SwiftData

@MainActor
enum SampleDataService {
    static func seedIfNeeded(in context: ModelContext) {
        let descriptor = FetchDescriptor<Goal>()
        let existing = (try? context.fetch(descriptor)) ?? []
        guard existing.isEmpty else { return }

        insertSampleData(in: context, now: .now)

        try? context.save()
    }

    static func loadJudgeDemo(
        in context: ModelContext,
        now: Date = .now,
        save: (ModelContext) throws -> Void = { try $0.save() },
        cancelNotifications: @MainActor () -> Void = {
            NotificationService.cancelAllManaged()
        }
    ) throws {
        do {
            try deleteAllModels(in: context)
            let goals = insertSampleData(in: context, now: now)
            seedJudgeDemoEvidence(in: context, mind: goals.mind, now: now)
            seedJudgeDemoReflection(in: context, now: now)
            try save(context)
        } catch {
            context.rollback()
            throw error
        }
        cancelNotifications()
    }

    static func resetAllData(
        in context: ModelContext,
        deleteModels: @MainActor (ModelContext) throws -> Void = {
            try deleteAllModels(in: $0)
        },
        save: (ModelContext) throws -> Void = { try $0.save() },
        cancelNotifications: @MainActor () -> Void = {
            NotificationService.cancelAllManaged()
        }
    ) throws {
        do {
            try deleteModels(context)
            try save(context)
        } catch {
            context.rollback()
            throw error
        }
        cancelNotifications()
    }
}

private extension SampleDataService {
    struct SampleGoals {
        let health: Goal
        let money: Goal
        let mind: Goal
    }

    @discardableResult
    static func insertSampleData(in context: ModelContext, now: Date) -> SampleGoals {
        let calendar = Calendar.current

        let healthYear = Goal(
            title: "Build a stronger health foundation",
            category: .health,
            goalType: .numeric,
            currentValue: 0,
            targetValue: 1,
            startValue: 0,
            unit: "",
            level: .yearly,
            startDate: calendar.date(byAdding: .day, value: -36, to: now) ?? now,
            deadline: calendar.date(byAdding: .day, value: 329, to: now) ?? now,
            notes: "Daily training, weight, sleep, and recovery compound into a healthier year."
        )

        let moneyYear = Goal(
            title: "Build financial breathing room",
            category: .money,
            goalType: .numeric,
            currentValue: 0,
            targetValue: 1,
            startValue: 0,
            unit: "",
            level: .yearly,
            startDate: calendar.date(byAdding: .day, value: -12, to: now) ?? now,
            deadline: calendar.date(byAdding: .day, value: 353, to: now) ?? now,
            notes: "Small weekly savings decisions roll into long-term stability."
        )

        let mindYear = Goal(
            title: "Create a calmer baseline",
            category: .mind,
            goalType: .numeric,
            currentValue: 0,
            targetValue: 1,
            startValue: 0,
            unit: "",
            level: .yearly,
            startDate: calendar.date(byAdding: .day, value: -20, to: now) ?? now,
            deadline: calendar.date(byAdding: .day, value: 345, to: now) ?? now,
            notes: "Mood, gratitude, meditation, and outdoor time are the daily levers."
        )

        let health = Goal(
            title: "Reach 70 kg",
            category: .health,
            goalType: .weight,
            currentValue: 76,
            targetValue: 70,
            startValue: 80,
            unit: "kg",
            parentGoalId: healthYear.id,
            level: .quarterly,
            startDate: calendar.date(byAdding: .day, value: -36, to: now) ?? now,
            deadline: calendar.date(byAdding: .day, value: 54, to: now) ?? now,
            notes: "Steady weight loss through workouts, sleep, and mindful meals."
        )

        let money = Goal(
            title: "Save ₹30,000",
            category: .money,
            goalType: .money,
            currentValue: 12_000,
            targetValue: 30_000,
            startValue: 0,
            unit: "₹",
            parentGoalId: moneyYear.id,
            level: .monthly,
            startDate: calendar.date(byAdding: .day, value: -12, to: now) ?? now,
            deadline: calendar.date(byAdding: .day, value: 18, to: now) ?? now,
            notes: "Save consistently and avoid avoidable spending."
        )

        let mind = Goal(
            title: "Improve mood to 8/10",
            category: .mind,
            goalType: .mood,
            currentValue: 6.8,
            targetValue: 8,
            startValue: 5,
            unit: "score",
            parentGoalId: mindYear.id,
            level: .quarterly,
            startDate: calendar.date(byAdding: .day, value: -20, to: now) ?? now,
            deadline: calendar.date(byAdding: .day, value: 40, to: now) ?? now,
            notes: "Build a calmer baseline through gratitude, meditation, and outdoor time."
        )

        [healthYear, moneyYear, mindYear, health, money, mind].forEach(context.insert)

        seedActions(in: context, health: health, money: money, mind: mind, now: now)
        seedLogs(in: context, health: health, money: money, mind: mind, now: now)
        seedHabits(in: context, health: health, mind: mind, now: now)

        return SampleGoals(health: health, money: money, mind: mind)
    }

    static func deleteAllModels(in context: ModelContext) throws {
        try deleteAll(Goal.self, in: context)
        try deleteAll(DailyLog.self, in: context)
        try deleteAll(DailyAction.self, in: context)
        try deleteAll(Reflection.self, in: context)
        try deleteAll(Habit.self, in: context)
        try deleteAll(HabitCompletion.self, in: context)
        try deleteAll(GeneratedCompass.self, in: context)
        try deleteAll(CompassExperiment.self, in: context)
        try deleteAll(CompassLearning.self, in: context)
    }

    static func seedActions(in context: ModelContext, health: Goal, money: Goal, mind: Goal, now: Date) {
        let actions = [
            DailyAction(title: "Complete workout", category: .health, linkedGoalId: health.id, isCompleted: false, date: now),
            DailyAction(title: "Save ₹500", category: .money, linkedGoalId: money.id, isCompleted: false, date: now),
            DailyAction(title: "Write one gratitude note", category: .mind, linkedGoalId: mind.id, isCompleted: true, date: now)
        ]

        actions.forEach(context.insert)
    }

    static func seedLogs(in context: ModelContext, health: Goal, money: Goal, mind: Goal, now: Date) {
        let calendar = Calendar.current
        let weights = [80.0, 79.2, 78.5, 77.8, 77.1, 76.4, 76.0]
        let moods = [5.2, 5.8, 6.1, 6.4, 6.2, 6.9, 7.1]
        let savings = [500.0, 800.0, 0.0, 1_500.0, 1_200.0, 0.0, 2_000.0]

        for offset in 0..<7 {
            let date = calendar.date(byAdding: .day, value: -6 + offset, to: now) ?? now

            context.insert(DailyLog(date: date, category: .health, logType: .weight, value: weights[offset], unit: "kg", linkedGoalId: health.id))
            context.insert(DailyLog(date: date, category: .mind, logType: .mood, value: moods[offset], unit: "score", linkedGoalId: mind.id))

            if savings[offset] > 0 {
                context.insert(DailyLog(date: date, category: .money, logType: .savings, value: savings[offset], unit: "₹", linkedGoalId: money.id))
            }

            if offset % 2 == 0 {
                context.insert(DailyLog(date: date, category: .health, logType: .workout, value: 1, unit: "done", linkedGoalId: health.id))
                context.insert(DailyAction(title: "Workout", category: .health, linkedGoalId: health.id, isCompleted: true, date: date))
            }

            if offset % 3 == 0 {
                context.insert(DailyLog(date: date, category: .mind, logType: .outdoorTime, value: 1, unit: "done", linkedGoalId: mind.id))
            }
        }
    }

    static func seedJudgeDemoEvidence(
        in context: ModelContext,
        mind: Goal,
        now: Date
    ) {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: now)
        let outdoorStress = [4.2, 3.9, 4.6, 3.8, 4.4, 4.0, 4.7, 3.6, 4.3, 4.1, 4.5]
        let comparisonStress = [7.2, 6.8, 7.5, 6.4, 7.0, 6.7, 7.8, 6.5, 7.1, 6.9]
        var outdoorIndex = 0
        var comparisonIndex = 0

        for index in 0..<21 {
            guard let day = calendar.date(
                byAdding: .day,
                value: -20 + index,
                to: startOfToday
            ) else { continue }

            let isOutdoorDay = index.isMultiple(of: 2)
            let stressValue: Double
            if isOutdoorDay {
                stressValue = outdoorStress[outdoorIndex]
                outdoorIndex += 1
                let outdoorDate = calendar.date(byAdding: .hour, value: 8, to: day) ?? day
                context.insert(DailyLog(
                    date: outdoorDate,
                    category: .mind,
                    logType: .outdoorTime,
                    value: Double(18 + (index % 4) * 5),
                    unit: "min",
                    note: index == 12 ? "A short walk between meetings." : "Quiet outdoor reset.",
                    linkedGoalId: mind.id,
                    createdAt: outdoorDate
                ))
            } else {
                stressValue = comparisonStress[comparisonIndex]
                comparisonIndex += 1
            }

            let stressDate = calendar.date(byAdding: .hour, value: 19, to: day) ?? day
            context.insert(DailyLog(
                date: stressDate,
                category: .mind,
                logType: .stress,
                value: stressValue,
                unit: "score",
                note: isOutdoorDay ? "Evening check-in after time outside." : "Evening check-in.",
                linkedGoalId: mind.id,
                createdAt: stressDate
            ))
        }
    }

    static func seedJudgeDemoReflection(in context: ModelContext, now: Date) {
        let calendar = Calendar.current
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start
            ?? calendar.startOfDay(for: now)
        context.insert(Reflection(
            weekStartDate: weekStart,
            wentWell: "Short outdoor breaks helped me return to work with a clearer head.",
            blockers: "Back-to-back meetings made it easy to stay indoors all day.",
            nextFocus: "Protect a small outdoor reset before the afternoon gets busy.",
            createdAt: now
        ))
    }

    static func deleteAll<T: PersistentModel>(
        _ type: T.Type,
        in context: ModelContext
    ) throws {
        let descriptor = FetchDescriptor<T>()
        let values = try context.fetch(descriptor)
        values.forEach(context.delete)
    }

    static func seedHabits(in context: ModelContext, health: Goal, mind: Goal, now: Date) {
        let calendar = Calendar.current

        let morningMeditation = Habit(
            title: "Meditate",
            category: .mind,
            routineTag: "Morning",
            scheduledTimeMinutes: 7 * 60,
            weekdayMask: 0b0111110,
            linkedGoalId: mind.id,
            notificationsEnabled: false,
            createdAt: calendar.date(byAdding: .day, value: -20, to: now) ?? now,
            updatedAt: now
        )

        let eveningGratitude = Habit(
            title: "Write one gratitude note",
            category: .mind,
            routineTag: "Evening",
            scheduledTimeMinutes: 21 * 60 + 30,
            weekdayMask: Habit.allDaysMask,
            linkedGoalId: mind.id,
            notificationsEnabled: false,
            createdAt: calendar.date(byAdding: .day, value: -14, to: now) ?? now,
            updatedAt: now
        )

        let morningWalk = Habit(
            title: "Outdoor walk",
            category: .health,
            routineTag: "Morning",
            scheduledTimeMinutes: 6 * 60 + 30,
            weekdayMask: 0b1000001,
            linkedGoalId: health.id,
            notificationsEnabled: false,
            createdAt: calendar.date(byAdding: .day, value: -10, to: now) ?? now,
            updatedAt: now
        )

        [morningMeditation, eveningGratitude, morningWalk].forEach(context.insert)

        for offset in 1...14 {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: now) else { continue }
            let weekday = calendar.component(.weekday, from: day)

            if morningMeditation.isScheduled(on: weekday), offset % 2 == 0 || offset % 5 == 1 {
                context.insert(HabitCompletion(
                    habit: morningMeditation,
                    habitId: morningMeditation.id,
                    date: day,
                    completedAt: day,
                    isCompleted: true
                ))
            }

            if eveningGratitude.isScheduled(on: weekday), offset % 3 != 0 {
                context.insert(HabitCompletion(
                    habit: eveningGratitude,
                    habitId: eveningGratitude.id,
                    date: day,
                    completedAt: day,
                    isCompleted: true
                ))
            }
        }
    }
}
