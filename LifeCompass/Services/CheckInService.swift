import Foundation
import SwiftData

@MainActor
enum CheckInService {
    @discardableResult
    static func saveLog(
        category: GoalCategory,
        logType: LogType,
        value: Double,
        note: String,
        linkedGoal: Goal?,
        in context: ModelContext
    ) throws -> DailyLog {
        let loggedValue = loggedValue(for: logType, enteredValue: value)
        let log = DailyLog(
            category: category,
            logType: logType,
            value: loggedValue,
            unit: logType.defaultUnit,
            note: note,
            linkedGoalId: linkedGoal?.id
        )

        context.insert(log)
        updateGoal(linkedGoal, logType: logType, loggedValue: loggedValue)

        try context.save()
        return log
    }

    static func isCompletionType(_ type: LogType) -> Bool {
        [.workout, .calorieTarget, .meditation, .outdoorTime, .socialConnection].contains(type)
    }
}

private extension CheckInService {
    static func loggedValue(for type: LogType, enteredValue: Double) -> Double {
        isCompletionType(type) || type == .gratitude ? 1 : enteredValue
    }

    static func updateGoal(_ goal: Goal?, logType: LogType, loggedValue: Double) {
        guard let goal else { return }

        switch logType {
        case .weight, .mood:
            goal.currentValue = loggedValue
        case .savings, .investment:
            goal.currentValue += loggedValue
        case .workout, .meditation, .outdoorTime, .socialConnection, .calorieTarget:
            if goal.goalType == .consistency {
                goal.currentValue += 1
            }
        default:
            break
        }

        goal.updatedAt = .now
    }
}
