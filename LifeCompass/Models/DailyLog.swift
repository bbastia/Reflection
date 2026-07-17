import Foundation
import SwiftData

@Model
final class DailyLog {
    var id: UUID
    var date: Date
    var category: GoalCategory
    var logType: LogType
    var value: Double
    var unit: String
    var note: String
    var linkedGoalId: UUID?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        date: Date = .now,
        category: GoalCategory,
        logType: LogType,
        value: Double,
        unit: String,
        note: String = "",
        linkedGoalId: UUID? = nil,
        createdAt: Date = .now
    ) {
        self.id = id
        self.date = date
        self.category = category
        self.logType = logType
        self.value = value
        self.unit = unit
        self.note = note
        self.linkedGoalId = linkedGoalId
        self.createdAt = createdAt
    }
}
