import Foundation
import SwiftData

@Model
final class Goal {
    var id: UUID
    var title: String
    var category: GoalCategory
    var goalType: GoalType
    var currentValue: Double
    var targetValue: Double
    var startValue: Double
    var unit: String
    var startDate: Date
    var deadline: Date
    var createdAt: Date
    var updatedAt: Date
    var isCompleted: Bool
    var notes: String
    var parentGoalId: UUID? = nil
    var level: GoalLevel? = nil
    var identityStatement: String? = nil
    var habitStackTrigger: String? = nil

    var resolvedLevel: GoalLevel {
        get { level ?? .monthly }
        set { level = newValue }
    }

    init(
        id: UUID = UUID(),
        title: String,
        category: GoalCategory,
        goalType: GoalType,
        currentValue: Double,
        targetValue: Double,
        startValue: Double,
        unit: String,
        parentGoalId: UUID? = nil,
        level: GoalLevel = .monthly,
        startDate: Date = .now,
        deadline: Date,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        isCompleted: Bool = false,
        notes: String = "",
        identityStatement: String? = nil,
        habitStackTrigger: String? = nil
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.goalType = goalType
        self.currentValue = currentValue
        self.targetValue = targetValue
        self.startValue = startValue
        self.unit = unit
        self.startDate = startDate
        self.deadline = deadline
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isCompleted = isCompleted
        self.notes = notes
        self.parentGoalId = parentGoalId
        self.resolvedLevel = level
        self.identityStatement = identityStatement
        self.habitStackTrigger = habitStackTrigger
    }
}
