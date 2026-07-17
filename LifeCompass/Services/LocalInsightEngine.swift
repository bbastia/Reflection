import Foundation

enum LocalInsightEngine {
    static func homeInsight(goals: [Goal], logs: [DailyLog], actions: [DailyAction]) -> String {
        let activeGoals = goals.filter { !$0.isCompleted }
        guard !activeGoals.isEmpty else {
            return "Start with one small goal. The first clear step creates momentum."
        }

        if let behind = activeGoals
            .map({ ($0, ProgressEngine.snapshot(for: $0, logs: logs, actions: actions)) })
            .first(where: { $0.1.status == .slightlyBehind }) {
            return "You are slightly behind your \(behind.0.category.title.lowercased()) goal. Focus on one small action today."
        }

        let completedToday = actions.filter {
            Calendar.current.isDateInToday($0.date) && $0.isCompleted
        }.count
        if completedToday > 0 {
            return "Small progress still counts. You have already completed \(completedToday) action\(completedToday == 1 ? "" : "s") today."
        }

        return "Choose one action you can finish today. Consistency turns plans into progress."
    }

    static func dashboardInsights(
        goals: [Goal],
        logs: [DailyLog],
        actions: [DailyAction]
    ) -> [String] {
        var insights: [String] = []

        if hasWorkoutMoodPattern(logs: logs) {
            insights.append("Your mood is highest on days when you complete movement or outdoor time.")
        }

        let moneyProgress = ProgressEngine.categoryProgress(
            category: .money,
            goals: goals,
            logs: logs
        )
        if moneyProgress > 0 && moneyProgress < 0.45 {
            insights.append("Your money goal is slightly behind because savings were lower this week.")
        }

        let completedHealthActions = actions.filter {
            $0.category == .health && $0.isCompleted
        }.count
        if completedHealthActions > 0 {
            insights.append("Your health progress improves on days when you log workouts.")
        }

        if insights.isEmpty {
            insights.append("Your dashboard gets smarter as you log daily choices across health, money, and mind.")
        }

        return insights
    }

    static func suggestedAction(for goal: Goal) -> String {
        switch goal.category {
        case .health:
            return goal.goalType == .weight
                ? "Log weight after your next routine."
                : "Complete one health action today."
        case .money:
            return "Save a small amount or track one expense."
        case .mind:
            return "Write one gratitude note or take a short outdoor walk."
        case .growth:
            return "Spend 20 focused minutes learning."
        case .relationships:
            return "Reach out to one person you care about."
        }
    }
}

private extension LocalInsightEngine {
    static func hasWorkoutMoodPattern(logs: [DailyLog]) -> Bool {
        let moodLogs = logs.filter { $0.logType == .mood }
        let movementLogs = logs.filter {
            $0.logType == .outdoorTime || $0.logType == .workout
        }
        guard moodLogs.count >= 2, !movementLogs.isEmpty else {
            return false
        }

        let activeDays = Set(
            movementLogs.map { Calendar.current.startOfDay(for: $0.date) }
        )
        let activeMoodAverage = moodLogs
            .filter { activeDays.contains(Calendar.current.startOfDay(for: $0.date)) }
            .map(\.value)
            .average
        let overallAverage = moodLogs.map(\.value).average

        return activeMoodAverage >= overallAverage
    }
}

private extension Array where Element == Double {
    var average: Double {
        guard !isEmpty else { return 0 }
        return reduce(0, +) / Double(count)
    }
}
