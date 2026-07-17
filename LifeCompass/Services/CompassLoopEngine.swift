import Foundation

struct MetricSummary: Equatable {
    let sampleCount: Int
    let mean: Double?
}

struct PatternCandidate: Identifiable, Equatable {
    var id: String { patternKind.rawValue }

    let patternKind: PatternKind
    let exposureLogType: LogType
    let outcomeLogType: LogType
    let outcomeDirection: OutcomeDirection
    let window: DateInterval
    let exposedOutcome: MetricSummary
    let comparisonOutcome: MetricSummary
    let supportingEvidenceLogIDs: [UUID]
    let counterEvidenceLogIDs: [UUID]
    var improvementDelta: Double?
}

struct PatternEvidencePolicy: Equatable {
    let minimumTotalOutcomeDays: Int
    let minimumOutcomeDaysPerGroup: Int
    let minimumImprovement: Double

    static let weekly = Self(
        minimumTotalOutcomeDays: 8,
        minimumOutcomeDaysPerGroup: 3,
        minimumImprovement: 0.5
    )
}

struct PatternEvidenceValidation: Equatable {
    let issues: [PatternEvidenceIssue]

    var isEligible: Bool { issues.isEmpty }
}

struct FollowUpPolicy: Equatable {
    let minimumOutcomeDaysPerPeriod: Int
    let minimumCompletedOpportunities: Int
    let minimumAdherenceRate: Double

    static let weekly = Self(
        minimumOutcomeDaysPerPeriod: 3,
        minimumCompletedOpportunities: 3,
        minimumAdherenceRate: 0.60
    )
}

struct ExperimentEvaluationInput: Equatable {
    let actionHabitId: UUID
    let outcomeLogType: LogType
    let outcomeDirection: OutcomeDirection
    let baselineWindow: DateInterval
    let experimentWindow: DateInterval
    let plannedOpportunityCount: Int
    let minimumMeaningfulChange: Double
    let wasCancelled: Bool
}

struct ExperimentFollowUp: Equatable {
    let verdict: ExperimentVerdict
    let reason: ExperimentVerdictReason
    let completedOpportunities: Int
    let plannedOpportunities: Int
    let adherenceRate: Double
    let baselineOutcome: MetricSummary
    let experimentOutcome: MetricSummary
    let improvementDelta: Double?
}

enum CompassLoopEngine {
    static func outdoorTimeStressCandidate(
        from logs: [DailyLog],
        window: DateInterval,
        calendar: Calendar = .current
    ) -> PatternCandidate {
        let windowedLogs = logs.filter { isInHalfOpenWindow($0.date, window) }
        let stressByDay = Dictionary(
            grouping: windowedLogs.filter(isValidStressLog),
            by: { calendar.startOfDay(for: $0.date) }
        )
        let outdoorByDay = Dictionary(
            grouping: windowedLogs.filter {
                $0.logType == .outdoorTime && $0.value.isFinite && $0.value > 0
            },
            by: { calendar.startOfDay(for: $0.date) }
        )
        let selectedStressByDay = stressByDay.compactMapValues(latestLog)
        let selectedOutdoorByDay = outdoorByDay.compactMapValues(latestLog)

        var exposedStressLogs: [DailyLog] = []
        var comparisonStressLogs: [DailyLog] = []
        var supportingLogs: [DailyLog] = []

        for day in selectedStressByDay.keys.sorted() {
            guard let stressLog = selectedStressByDay[day] else { continue }

            if let outdoorLog = selectedOutdoorByDay[day] {
                exposedStressLogs.append(stressLog)
                supportingLogs.append(outdoorLog)
                supportingLogs.append(stressLog)
            } else {
                comparisonStressLogs.append(stressLog)
            }
        }

        let exposedOutcome = metricSummary(for: exposedStressLogs)
        let comparisonOutcome = metricSummary(for: comparisonStressLogs)

        return PatternCandidate(
            patternKind: .outdoorTimeAndStress,
            exposureLogType: .outdoorTime,
            outcomeLogType: .stress,
            outcomeDirection: .lowerIsBetter,
            window: window,
            exposedOutcome: exposedOutcome,
            comparisonOutcome: comparisonOutcome,
            supportingEvidenceLogIDs: sortedUniqueEvidenceIDs(from: supportingLogs),
            counterEvidenceLogIDs: sortedUniqueEvidenceIDs(from: comparisonStressLogs),
            improvementDelta: improvement(
                baseline: comparisonOutcome.mean,
                observed: exposedOutcome.mean,
                direction: .lowerIsBetter
            )
        )
    }

    static func validateEvidence(
        for candidate: PatternCandidate,
        policy: PatternEvidencePolicy = .weekly
    ) -> PatternEvidenceValidation {
        var issues: [PatternEvidenceIssue] = []

        if !candidate.window.duration.isFinite || candidate.window.duration <= 0 {
            issues.append(.invalidWindow)
        }

        let totalOutcomeDays =
            candidate.exposedOutcome.sampleCount + candidate.comparisonOutcome.sampleCount
        if totalOutcomeDays < policy.minimumTotalOutcomeDays {
            issues.append(.insufficientTotalOutcomeDays)
        }
        if candidate.exposedOutcome.sampleCount < policy.minimumOutcomeDaysPerGroup {
            issues.append(.insufficientExposedOutcomeDays)
        }
        if candidate.comparisonOutcome.sampleCount < policy.minimumOutcomeDaysPerGroup {
            issues.append(.insufficientComparisonOutcomeDays)
        }
        if candidate.improvementDelta?.isFinite != true ||
            candidate.improvementDelta! < policy.minimumImprovement {
            issues.append(.improvementBelowThreshold)
        }

        return PatternEvidenceValidation(issues: issues)
    }

    static func followUp(
        for experiment: ExperimentEvaluationInput,
        logs: [DailyLog],
        completions: [HabitCompletion],
        asOf date: Date = .now,
        calendar: Calendar = .current,
        policy: FollowUpPolicy = .weekly
    ) -> ExperimentFollowUp {
        let baselineOutcome = outcomeSummary(
            from: logs,
            type: experiment.outcomeLogType,
            window: experiment.baselineWindow,
            asOf: date,
            calendar: calendar
        )
        let experimentOutcome = outcomeSummary(
            from: logs,
            type: experiment.outcomeLogType,
            window: experiment.experimentWindow,
            asOf: date,
            calendar: calendar
        )
        let completedOpportunities = completedOpportunityCount(
            for: experiment,
            completions: completions,
            asOf: date,
            calendar: calendar
        )
        let adherenceRate = experiment.plannedOpportunityCount > 0
            ? min(
                1,
                Double(completedOpportunities) / Double(experiment.plannedOpportunityCount)
            )
            : 0
        let improvementDelta = improvement(
            baseline: baselineOutcome.mean,
            observed: experimentOutcome.mean,
            direction: experiment.outcomeDirection
        )

        func result(
            verdict: ExperimentVerdict,
            reason: ExperimentVerdictReason
        ) -> ExperimentFollowUp {
            ExperimentFollowUp(
                verdict: verdict,
                reason: reason,
                completedOpportunities: completedOpportunities,
                plannedOpportunities: experiment.plannedOpportunityCount,
                adherenceRate: adherenceRate,
                baselineOutcome: baselineOutcome,
                experimentOutcome: experimentOutcome,
                improvementDelta: improvementDelta
            )
        }

        if experiment.wasCancelled {
            return result(verdict: .inconclusive, reason: .cancelled)
        }

        guard isValidConfiguration(experiment) else {
            return result(verdict: .inconclusive, reason: .invalidConfiguration)
        }

        guard date >= experiment.experimentWindow.end else {
            return result(verdict: .inconclusive, reason: .experimentInProgress)
        }

        guard completedOpportunities >= policy.minimumCompletedOpportunities,
              adherenceRate >= policy.minimumAdherenceRate else {
            return result(verdict: .inconclusive, reason: .insufficientAdherence)
        }

        guard baselineOutcome.sampleCount >= policy.minimumOutcomeDaysPerPeriod else {
            return result(verdict: .inconclusive, reason: .insufficientBaselineOutcomes)
        }

        guard experimentOutcome.sampleCount >= policy.minimumOutcomeDaysPerPeriod else {
            return result(verdict: .inconclusive, reason: .insufficientExperimentOutcomes)
        }

        if let improvementDelta,
           improvementDelta >= experiment.minimumMeaningfulChange {
            return result(verdict: .promising, reason: .meaningfulImprovement)
        }

        if let improvementDelta,
           improvementDelta < 0 {
            return result(verdict: .notSupported, reason: .oppositeDirection)
        }

        return result(verdict: .notSupported, reason: .belowMeaningfulChange)
    }
}

private extension CompassLoopEngine {
    static func isInHalfOpenWindow(_ date: Date, _ window: DateInterval) -> Bool {
        date >= window.start && date < window.end
    }

    static func isValidStressLog(_ log: DailyLog) -> Bool {
        log.logType == .stress && log.value.isFinite && (1...10).contains(log.value)
    }

    static func isValidOutcomeLog(_ log: DailyLog, type: LogType) -> Bool {
        guard log.logType == type, log.value.isFinite else { return false }
        return type != .stress || (1...10).contains(log.value)
    }

    static func latestLog(in logs: [DailyLog]) -> DailyLog? {
        var winner: DailyLog?

        for log in logs {
            guard let currentWinner = winner else {
                winner = log
                continue
            }

            if isLater(log, than: currentWinner) {
                winner = log
            }
        }

        return winner
    }

    static func isLater(_ lhs: DailyLog, than rhs: DailyLog) -> Bool {
        if lhs.date != rhs.date {
            return lhs.date > rhs.date
        }
        if lhs.createdAt != rhs.createdAt {
            return lhs.createdAt > rhs.createdAt
        }
        return lhs.id.uuidString > rhs.id.uuidString
    }

    static func metricSummary(for logs: [DailyLog]) -> MetricSummary {
        guard !logs.isEmpty else {
            return MetricSummary(sampleCount: 0, mean: nil)
        }

        return MetricSummary(
            sampleCount: logs.count,
            mean: logs.reduce(0) { $0 + $1.value } / Double(logs.count)
        )
    }

    static func outcomeSummary(
        from logs: [DailyLog],
        type: LogType,
        window: DateInterval,
        asOf date: Date,
        calendar: Calendar
    ) -> MetricSummary {
        let groupedLogs = Dictionary(
            grouping: logs.filter {
                isInHalfOpenWindow($0.date, window) &&
                    $0.date <= date &&
                    isValidOutcomeLog($0, type: type)
            },
            by: { calendar.startOfDay(for: $0.date) }
        )
        let selectedLogs = groupedLogs
            .compactMapValues(latestLog)
            .sorted { $0.key < $1.key }
            .map(\.value)

        return metricSummary(for: selectedLogs)
    }

    static func sortedUniqueEvidenceIDs(from logs: [DailyLog]) -> [UUID] {
        var logsByID: [UUID: DailyLog] = [:]

        for log in logs {
            guard let existing = logsByID[log.id] else {
                logsByID[log.id] = log
                continue
            }

            if evidenceSortsBefore(log, existing) {
                logsByID[log.id] = log
            }
        }

        return logsByID.values
            .sorted(by: evidenceSortsBefore)
            .map(\.id)
    }

    static func evidenceSortsBefore(_ lhs: DailyLog, _ rhs: DailyLog) -> Bool {
        if lhs.date != rhs.date {
            return lhs.date < rhs.date
        }
        if lhs.logType.rawValue != rhs.logType.rawValue {
            return lhs.logType.rawValue < rhs.logType.rawValue
        }
        return lhs.id.uuidString < rhs.id.uuidString
    }

    static func completedOpportunityCount(
        for experiment: ExperimentEvaluationInput,
        completions: [HabitCompletion],
        asOf date: Date,
        calendar: Calendar
    ) -> Int {
        let completedDays = Set(
            completions
                .filter {
                    $0.habitId == experiment.actionHabitId &&
                        $0.isCompleted &&
                        isInHalfOpenWindow($0.date, experiment.experimentWindow) &&
                        $0.date <= date
                }
                .map { calendar.startOfDay(for: $0.date) }
        )

        return min(completedDays.count, max(0, experiment.plannedOpportunityCount))
    }

    static func improvement(
        baseline: Double?,
        observed: Double?,
        direction: OutcomeDirection
    ) -> Double? {
        guard let baseline,
              let observed,
              baseline.isFinite,
              observed.isFinite else {
            return nil
        }

        switch direction {
        case .lowerIsBetter:
            return baseline - observed
        case .higherIsBetter:
            return observed - baseline
        }
    }

    static func isValidConfiguration(_ experiment: ExperimentEvaluationInput) -> Bool {
        experiment.baselineWindow.duration.isFinite &&
            experiment.baselineWindow.duration > 0 &&
            experiment.experimentWindow.duration.isFinite &&
            experiment.experimentWindow.duration > 0 &&
            experiment.baselineWindow.end <= experiment.experimentWindow.start &&
            experiment.plannedOpportunityCount > 0 &&
            experiment.minimumMeaningfulChange.isFinite &&
            experiment.minimumMeaningfulChange > 0
    }
}
