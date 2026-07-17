import Foundation
import SwiftUI

enum GoalCategory: String, Codable, CaseIterable, Identifiable {
    case health
    case money
    case mind
    case growth
    case relationships

    var id: String { rawValue }

    var title: String {
        switch self {
        case .health: "Health"
        case .money: "Money"
        case .mind: "Mind"
        case .growth: "Growth"
        case .relationships: "Relationships"
        }
    }

    var symbol: String {
        switch self {
        case .health: "heart.fill"
        case .money: "creditcard.fill"
        case .mind: "brain.head.profile"
        case .growth: "leaf.fill"
        case .relationships: "person.2.fill"
        }
    }

    var accentColor: Color {
        switch self {
        case .health: AppColors.health
        case .money: AppColors.money
        case .mind: AppColors.mind
        case .growth: AppColors.growth
        case .relationships: AppColors.relationships
        }
    }
}

enum GoalType: String, Codable, CaseIterable, Identifiable {
    case numeric
    case weight
    case money
    case mood
    case consistency
    case custom

    var id: String { rawValue }

    var title: String {
        switch self {
        case .numeric: "Numeric Goal"
        case .weight: "Weight Goal"
        case .money: "Money Goal"
        case .mood: "Mood Goal"
        case .consistency: "Consistency Goal"
        case .custom: "Custom Goal"
        }
    }
}

enum GoalLevel: String, Codable, CaseIterable, Identifiable {
    case lifetime
    case yearly
    case quarterly
    case monthly
    case weekly
    case daily

    var id: String { rawValue }

    var title: String {
        switch self {
        case .lifetime: "Lifetime"
        case .yearly: "Yearly"
        case .quarterly: "Quarterly"
        case .monthly: "Monthly"
        case .weekly: "Weekly"
        case .daily: "Daily"
        }
    }

    var rank: Int {
        switch self {
        case .lifetime: 0
        case .yearly: 1
        case .quarterly: 2
        case .monthly: 3
        case .weekly: 4
        case .daily: 5
        }
    }

    var nextChildLevel: GoalLevel? {
        switch self {
        case .lifetime: .yearly
        case .yearly: .quarterly
        case .quarterly: .monthly
        case .monthly: .weekly
        case .weekly: .daily
        case .daily: nil
        }
    }

    var canHaveChildren: Bool {
        nextChildLevel != nil
    }
}

enum LogType: String, Codable, CaseIterable, Identifiable {
    case weight
    case workout
    case steps
    case sleep
    case calorieTarget
    case savings
    case spending
    case investment
    case mood
    case stress
    case gratitude
    case meditation
    case outdoorTime
    case socialConnection
    case custom

    var id: String { rawValue }

    var title: String {
        switch self {
        case .weight: "Weight"
        case .workout: "Workout"
        case .steps: "Steps"
        case .sleep: "Sleep"
        case .calorieTarget: "Calories Met"
        case .savings: "Savings"
        case .spending: "Spending"
        case .investment: "Investment"
        case .mood: "Mood"
        case .stress: "Stress"
        case .gratitude: "Gratitude"
        case .meditation: "Meditation"
        case .outdoorTime: "Outdoor Time"
        case .socialConnection: "Social Connection"
        case .custom: "Custom"
        }
    }

    var defaultUnit: String {
        switch self {
        case .weight: "kg"
        case .workout, .calorieTarget, .meditation, .outdoorTime, .socialConnection: "done"
        case .steps: "steps"
        case .sleep: "hours"
        case .savings, .spending, .investment: "₹"
        case .mood, .stress: "score"
        case .gratitude, .custom: ""
        }
    }

    static func available(for category: GoalCategory) -> [LogType] {
        switch category {
        case .health:
            [.weight, .workout, .steps, .sleep, .calorieTarget]
        case .money:
            [.savings, .spending, .investment]
        case .mind:
            [.mood, .stress, .gratitude, .meditation, .outdoorTime, .socialConnection]
        case .growth, .relationships:
            [.custom]
        }
    }
}

enum GoalStatus: String, CaseIterable, Identifiable {
    case ahead
    case onTrack
    case slightlyBehind
    case completed

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ahead: "Ahead"
        case .onTrack: "On Track"
        case .slightlyBehind: "Slightly Behind"
        case .completed: "Completed"
        }
    }

    var supportiveText: String {
        switch self {
        case .ahead:
            "You are building strong momentum."
        case .onTrack:
            "Small progress still counts."
        case .slightlyBehind:
            "Focus on one small action today."
        case .completed:
            "You followed through on this goal."
        }
    }

    var color: Color {
        switch self {
        case .ahead: AppColors.mint
        case .onTrack: AppColors.blue
        case .slightlyBehind: AppColors.amber
        case .completed: AppColors.green
        }
    }
}
