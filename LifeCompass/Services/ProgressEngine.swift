import Foundation

struct ProgressSnapshot {
    let outcomeProgress: Double
    let actionConsistency: Double
    let timelineProgress: Double
    let status: GoalStatus

    var percentText: String {
        outcomeProgress.formatted(.percent.precision(.fractionLength(0)))
    }
}

enum ProgressEngine {
    static func snapshot(
        for goal: Goal,
        in goals: [Goal] = [],
        logs: [DailyLog] = [],
        actions: [DailyAction] = [],
        now: Date = .now
    ) -> ProgressSnapshot {
        let outcome = goals.isEmpty ? outcomeProgress(for: goal, logs: logs, now: now) : rollupProgress(for: goal, in: goals, logs: logs, now: now)
        let timeline = timelineProgress(for: goal, now: now)
        let consistency = actionConsistency(for: goal, actions: actions)
        let status = status(for: goal, outcomeProgress: outcome, timelineProgress: timeline)

        return ProgressSnapshot(
            outcomeProgress: outcome,
            actionConsistency: consistency,
            timelineProgress: timeline,
            status: status
        )
    }

    static func rollupProgress(
        for goal: Goal,
        in goals: [Goal],
        logs: [DailyLog] = [],
        now: Date = .now,
        visited: Set<UUID> = []
    ) -> Double {
        guard !visited.contains(goal.id) else {
            return outcomeProgress(for: goal, logs: logs, now: now)
        }

        let children = childGoals(of: goal, in: goals)
        guard !children.isEmpty else {
            return outcomeProgress(for: goal, logs: logs, now: now)
        }

        let nextVisited = visited.union([goal.id])
        let total = children.reduce(0) { partial, child in
            partial + rollupProgress(for: child, in: goals, logs: logs, now: now, visited: nextVisited)
        }

        return clamp(total / Double(children.count))
    }

    static func outcomeProgress(for goal: Goal, logs: [DailyLog] = [], now: Date = .now) -> Double {
        if goal.isCompleted {
            return 1
        }

        if goal.goalType == .mood {
            return moodProgress(for: goal, logs: logs, now: now)
        }

        if goal.goalType == .consistency {
            guard goal.targetValue > 0 else { return 0 }
            return clamp(goal.currentValue / goal.targetValue)
        }

        let distance = goal.targetValue - goal.startValue
        guard distance != 0 else { return goal.currentValue == goal.targetValue ? 1 : 0 }

        if goal.targetValue < goal.startValue {
            return clamp((goal.startValue - goal.currentValue) / (goal.startValue - goal.targetValue))
        } else {
            return clamp((goal.currentValue - goal.startValue) / distance)
        }
    }

    static func timelineProgress(for goal: Goal, now: Date = .now) -> Double {
        let totalDays = Calendar.current.dateComponents([.day], from: goal.startDate.startOfDay, to: goal.deadline.startOfDay).day ?? 0
        let elapsedDays = Calendar.current.dateComponents([.day], from: goal.startDate.startOfDay, to: now.startOfDay).day ?? 0

        guard totalDays > 0 else { return now >= goal.deadline ? 1 : 0 }
        return clamp(Double(elapsedDays) / Double(totalDays))
    }

    static func actionConsistency(for goal: Goal, actions: [DailyAction]) -> Double {
        let linkedActions = actions.filter { $0.linkedGoalId == goal.id }
        guard !linkedActions.isEmpty else {
            return goal.goalType == .consistency ? outcomeProgress(for: goal) : 0
        }

        let completed = linkedActions.filter(\.isCompleted).count
        return clamp(Double(completed) / Double(linkedActions.count))
    }

    static func status(for goal: Goal, outcomeProgress: Double, timelineProgress: Double) -> GoalStatus {
        if goal.isCompleted || outcomeProgress >= 1 {
            return .completed
        }

        if outcomeProgress >= timelineProgress + 0.1 {
            return .ahead
        }

        if outcomeProgress >= timelineProgress - 0.1 {
            return .onTrack
        }

        return .slightlyBehind
    }

    static func lifeProgress(goals: [Goal], logs: [DailyLog] = []) -> Double {
        let activeGoals = goals.filter { !$0.isCompleted }
        guard !activeGoals.isEmpty else { return 0 }

        let categories = GoalCategory.allCases.filter { category in
            activeGoals.contains(where: { $0.category == category })
        }

        guard !categories.isEmpty else { return 0 }

        let categoryAverage = categories.map { categoryProgress(category: $0, goals: activeGoals, logs: logs) }
        return categoryAverage.reduce(0, +) / Double(categoryAverage.count)
    }

    static func categoryProgress(category: GoalCategory, goals: [Goal], logs: [DailyLog] = []) -> Double {
        let activeCategoryGoals = goals.filter { $0.category == category && !$0.isCompleted }
        let rootGoals = activeCategoryGoals.filter { $0.parentGoalId == nil }
        let categoryGoals = rootGoals.isEmpty ? activeCategoryGoals : rootGoals
        guard !categoryGoals.isEmpty else { return 0 }

        let total = categoryGoals.reduce(0) { partial, goal in
            partial + rollupProgress(for: goal, in: goals, logs: logs)
        }

        return clamp(total / Double(categoryGoals.count))
    }

    static func childGoals(of goal: Goal, in goals: [Goal]) -> [Goal] {
        goals
            .filter { $0.parentGoalId == goal.id }
            .sorted { lhs, rhs in
                if lhs.resolvedLevel.rank == rhs.resolvedLevel.rank {
                    return lhs.createdAt < rhs.createdAt
                }
                return lhs.resolvedLevel.rank < rhs.resolvedLevel.rank
            }
    }

    static func ancestors(of goal: Goal, in goals: [Goal]) -> [Goal] {
        var result: [Goal] = []
        var currentParentId = goal.parentGoalId
        var visited = Set<UUID>()

        while let parentId = currentParentId,
              !visited.contains(parentId),
              let parent = goals.first(where: { $0.id == parentId }) {
            result.insert(parent, at: 0)
            visited.insert(parentId)
            currentParentId = parent.parentGoalId
        }

        return result
    }

    static func descendantIDs(of goal: Goal, in goals: [Goal]) -> Set<UUID> {
        descendantIDs(of: goal, in: goals, visited: [goal.id])
    }

    private static func descendantIDs(of goal: Goal, in goals: [Goal], visited: Set<UUID>) -> Set<UUID> {
        let children = childGoals(of: goal, in: goals)
            .filter { !visited.contains($0.id) }

        return children.reduce(Set(children.map(\.id))) { partial, child in
            partial.union(descendantIDs(of: child, in: goals, visited: visited.union([child.id])))
        }
    }

    static func eligibleParents(for goal: Goal?, level: GoalLevel, in goals: [Goal]) -> [Goal] {
        let blockedIDs: Set<UUID>
        if let goal {
            blockedIDs = descendantIDs(of: goal, in: goals).union([goal.id])
        } else {
            blockedIDs = []
        }

        return goals
            .filter { candidate in
                candidate.resolvedLevel.rank < level.rank && !blockedIDs.contains(candidate.id)
            }
            .sorted { lhs, rhs in
                if lhs.resolvedLevel.rank == rhs.resolvedLevel.rank {
                    return lhs.title < rhs.title
                }
                return lhs.resolvedLevel.rank < rhs.resolvedLevel.rank
            }
    }

    static func clamp(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }
}

private extension ProgressEngine {
    static func moodProgress(for goal: Goal, logs: [DailyLog], now: Date) -> Double {
        let lowerBound = Calendar.current.date(byAdding: .day, value: -30, to: now) ?? now
        let moodLogs = logs.filter { log in
            log.logType == .mood &&
            log.date >= lowerBound &&
            (log.linkedGoalId == goal.id || log.category == .mind)
        }

        let currentAverage: Double
        if moodLogs.isEmpty {
            currentAverage = goal.currentValue
        } else {
            currentAverage = moodLogs.reduce(0) { $0 + $1.value } / Double(moodLogs.count)
        }

        let distance = goal.targetValue - goal.startValue
        guard distance != 0 else { return currentAverage >= goal.targetValue ? 1 : 0 }
        return clamp((currentAverage - goal.startValue) / distance)
    }
}

private extension Date {
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
}
