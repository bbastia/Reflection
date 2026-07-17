import Foundation
import SwiftData

@Model
final class Habit {
    @Attribute(.unique) var id: UUID
    var title: String
    var category: GoalCategory
    var routineTag: String?
    var scheduledTimeMinutes: Int
    var weekdayMask: Int
    var linkedGoalId: UUID?
    var notificationsEnabled: Bool
    var isArchived: Bool
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \HabitCompletion.habit)
    var completions: [HabitCompletion] = []

    init(
        id: UUID = UUID(),
        title: String,
        category: GoalCategory,
        routineTag: String? = nil,
        scheduledTimeMinutes: Int,
        weekdayMask: Int = Habit.allDaysMask,
        linkedGoalId: UUID? = nil,
        notificationsEnabled: Bool = true,
        isArchived: Bool = false,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.routineTag = routineTag
        self.scheduledTimeMinutes = scheduledTimeMinutes
        self.weekdayMask = weekdayMask
        self.linkedGoalId = linkedGoalId
        self.notificationsEnabled = notificationsEnabled
        self.isArchived = isArchived
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

extension Habit {
    static let allDaysMask: Int = 0b1111111

    var scheduledHour: Int { scheduledTimeMinutes / 60 }
    var scheduledMinute: Int { scheduledTimeMinutes % 60 }

    func isScheduled(on weekday: Int) -> Bool {
        guard (1...7).contains(weekday) else { return false }
        return weekdayMask & (1 << (weekday - 1)) != 0
    }

    func formattedTime(calendar: Calendar = .current) -> String {
        var components = DateComponents()
        components.hour = scheduledHour
        components.minute = scheduledMinute
        let date = calendar.date(from: components) ?? .now
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }

    func weekdayDots() -> [(weekday: Int, isOn: Bool)] {
        (1...7).map { ($0, isScheduled(on: $0)) }
    }

    static func minutes(from date: Date, calendar: Calendar = .current) -> Int {
        let components = calendar.dateComponents([.hour, .minute], from: date)
        return (components.hour ?? 0) * 60 + (components.minute ?? 0)
    }

    static func date(fromMinutes minutes: Int, on day: Date = .now, calendar: Calendar = .current) -> Date {
        let base = calendar.startOfDay(for: day)
        return calendar.date(byAdding: .minute, value: minutes, to: base) ?? base
    }

    static func distinctRoutineTags(in habits: [Habit]) -> [String] {
        let tags = habits
            .filter { !$0.isArchived }
            .compactMap { $0.routineTag?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let frequency = Dictionary(grouping: tags, by: { $0 }).mapValues(\.count)
        return frequency.keys.sorted { (frequency[$0] ?? 0) > (frequency[$1] ?? 0) }
    }
}
