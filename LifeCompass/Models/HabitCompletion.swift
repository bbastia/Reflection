import Foundation
import SwiftData

@Model
final class HabitCompletion {
    @Attribute(.unique) var id: UUID
    var habit: Habit?
    var habitId: UUID
    var date: Date
    var completedAt: Date?
    var isCompleted: Bool
    var note: String

    init(
        id: UUID = UUID(),
        habit: Habit? = nil,
        habitId: UUID,
        date: Date,
        completedAt: Date? = nil,
        isCompleted: Bool = false,
        note: String = ""
    ) {
        self.id = id
        self.habit = habit
        self.habitId = habitId
        self.date = Calendar.current.startOfDay(for: date)
        self.completedAt = completedAt
        self.isCompleted = isCompleted
        self.note = note
    }
}
