import Foundation
import SwiftData

@Model
final class CompassExperiment {
    @Attribute(.unique) var id: UUID
    var patternKind: PatternKind
    var habitId: UUID
    var title: String
    var ifCue: String
    var thenAction: String
    var fallback: String
    var outcomeLogType: LogType
    var outcomeDirection: OutcomeDirection
    var baselineStart: Date
    var baselineEnd: Date
    var experimentStart: Date
    var experimentEnd: Date
    var plannedOpportunityCount: Int
    var minimumMeaningfulChange: Double
    var verdict: ExperimentVerdict?
    var reason: ExperimentVerdictReason?
    var decision: ExperimentDecision?
    var reviewedAt: Date?
    var cancelledAt: Date?
    var createdAt: Date

    var isActive: Bool {
        cancelledAt == nil && reviewedAt == nil
    }

    var evaluationInput: ExperimentEvaluationInput {
        ExperimentEvaluationInput(
            actionHabitId: habitId,
            outcomeLogType: outcomeLogType,
            outcomeDirection: outcomeDirection,
            baselineWindow: Self.normalizedInterval(
                start: baselineStart,
                end: baselineEnd
            ),
            experimentWindow: Self.normalizedInterval(
                start: experimentStart,
                end: experimentEnd
            ),
            plannedOpportunityCount: plannedOpportunityCount,
            minimumMeaningfulChange: minimumMeaningfulChange,
            wasCancelled: cancelledAt != nil
        )
    }

    init(
        id: UUID = UUID(),
        patternKind: PatternKind,
        habitId: UUID,
        title: String,
        ifCue: String,
        thenAction: String,
        fallback: String,
        outcomeLogType: LogType,
        outcomeDirection: OutcomeDirection,
        baselineStart: Date,
        baselineEnd: Date,
        experimentStart: Date,
        experimentEnd: Date,
        plannedOpportunityCount: Int,
        minimumMeaningfulChange: Double,
        verdict: ExperimentVerdict? = nil,
        reason: ExperimentVerdictReason? = nil,
        decision: ExperimentDecision? = nil,
        reviewedAt: Date? = nil,
        cancelledAt: Date? = nil,
        createdAt: Date = .now
    ) {
        self.id = id
        self.patternKind = patternKind
        self.habitId = habitId
        self.title = title
        self.ifCue = ifCue
        self.thenAction = thenAction
        self.fallback = fallback
        self.outcomeLogType = outcomeLogType
        self.outcomeDirection = outcomeDirection
        self.baselineStart = baselineStart
        self.baselineEnd = baselineEnd
        self.experimentStart = experimentStart
        self.experimentEnd = experimentEnd
        self.plannedOpportunityCount = plannedOpportunityCount
        self.minimumMeaningfulChange = minimumMeaningfulChange
        self.verdict = verdict
        self.reason = reason
        self.decision = decision
        self.reviewedAt = reviewedAt
        self.cancelledAt = cancelledAt
        self.createdAt = createdAt
    }
}

private extension CompassExperiment {
    static func normalizedInterval(start: Date, end: Date) -> DateInterval {
        let duration = end.timeIntervalSince(start)
        guard duration.isFinite, duration > 0 else {
            return DateInterval(start: start, duration: 0)
        }
        return DateInterval(start: start, duration: duration)
    }
}
