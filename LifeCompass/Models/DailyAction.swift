import Foundation
import SwiftData

@Model
final class DailyAction {
    var id: UUID
    var title: String
    var category: GoalCategory
    var linkedGoalId: UUID?
    var isCompleted: Bool
    var date: Date
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        category: GoalCategory,
        linkedGoalId: UUID? = nil,
        isCompleted: Bool = false,
        date: Date = .now,
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.linkedGoalId = linkedGoalId
        self.isCompleted = isCompleted
        self.date = date
        self.createdAt = createdAt
    }
}
