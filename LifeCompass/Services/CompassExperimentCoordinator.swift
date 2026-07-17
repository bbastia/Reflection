import Foundation
import SwiftData

struct ApprovedCompassPlan: Equatable {
    let title: String
    let ifCue: String
    let thenAction: String
    let fallback: String
    let scheduledTimeMinutes: Int
    let weekdayMask: Int
    let notificationOptIn: Bool
    let durationDays: Int
    let plannedOpportunityCount: Int
}

enum CompassExperimentCoordinatorError: Error, Equatable {
    case invalidPlan
    case activeExperimentExists
    case unsavedChanges
    case experimentNotActive
    case experimentNotReviewable
    case conflictingDecision
}

@MainActor
enum CompassExperimentCoordinator {
    struct Dependencies {
        let now: () -> Date
        let save: (ModelContext) throws -> Void
        let requestAuthorization: () async -> Bool
        let scheduleHabit: (Habit) async throws -> Void
        let scheduleFollowUp: (CompassExperiment, Calendar) async throws -> Void
        let cancelHabit: @MainActor (Habit) -> Void
        let cancelFollowUp: @MainActor (UUID) -> Void

        static var live: Self {
            Self(
                now: { .now },
                save: { try $0.save() },
                requestAuthorization: {
                    await NotificationService.requestAuthorization()
                },
                scheduleHabit: { habit in
                    _ = await NotificationService.reschedule(habit)
                },
                scheduleFollowUp: { experiment, calendar in
                    try await NotificationService.scheduleFollowUp(
                        for: experiment,
                        calendar: calendar
                    )
                },
                cancelHabit: { NotificationService.cancel($0) },
                cancelFollowUp: { NotificationService.cancelFollowUp(for: $0) }
            )
        }
    }

    static func approve(
        draft: GeneratedCompass,
        editedPlan: ApprovedCompassPlan,
        in context: ModelContext,
        calendar: Calendar = .current
    ) async throws -> CompassExperiment {
        try await approve(
            draft: draft,
            editedPlan: editedPlan,
            in: context,
            calendar: calendar,
            dependencies: .live
        )
    }

    static func approve(
        draft: GeneratedCompass,
        editedPlan: ApprovedCompassPlan,
        in context: ModelContext,
        calendar: Calendar,
        dependencies: Dependencies
    ) async throws -> CompassExperiment {
        guard !context.hasChanges else {
            throw CompassExperimentCoordinatorError.unsavedChanges
        }

        let approvalDate = dependencies.now()
        let experimentStart = calendar.startOfDay(for: approvalDate)
        guard
            let experimentEnd = calendar.date(
                byAdding: .day,
                value: editedPlan.durationDays,
                to: experimentStart
            ),
            let baselineStart = calendar.date(
                byAdding: .day,
                value: -7,
                to: experimentStart
            ),
            isValid(
                editedPlan,
                experimentStart: experimentStart,
                experimentEnd: experimentEnd,
                calendar: calendar
            )
        else {
            throw CompassExperimentCoordinatorError.invalidPlan
        }

        let experiments = try context.fetch(FetchDescriptor<CompassExperiment>())
        guard !experiments.contains(where: \.isActive) else {
            throw CompassExperimentCoordinatorError.activeExperimentExists
        }

        let habit = Habit(
            title: editedPlan.title.trimmed,
            category: .mind,
            routineTag: "Compass",
            scheduledTimeMinutes: editedPlan.scheduledTimeMinutes,
            weekdayMask: editedPlan.weekdayMask,
            notificationsEnabled: editedPlan.notificationOptIn,
            createdAt: approvalDate,
            updatedAt: approvalDate
        )
        let experiment = CompassExperiment(
            patternKind: draft.patternKind,
            habitId: habit.id,
            title: editedPlan.title.trimmed,
            ifCue: editedPlan.ifCue.trimmed,
            thenAction: editedPlan.thenAction.trimmed,
            fallback: editedPlan.fallback.trimmed,
            outcomeLogType: draft.outcomeLogType,
            outcomeDirection: outcomeDirection(for: draft),
            baselineStart: baselineStart,
            baselineEnd: experimentStart,
            experimentStart: experimentStart,
            experimentEnd: experimentEnd,
            plannedOpportunityCount: editedPlan.plannedOpportunityCount,
            minimumMeaningfulChange: PatternEvidencePolicy.weekly.minimumImprovement,
            createdAt: approvalDate
        )

        context.insert(habit)
        context.insert(experiment)
        context.delete(draft)

        do {
            try dependencies.save(context)
        } catch {
            context.rollback()
            throw error
        }

        guard editedPlan.notificationOptIn else { return experiment }
        guard await dependencies.requestAuthorization() else { return experiment }

        do {
            try await dependencies.scheduleHabit(habit)
        } catch {
            // Notification scheduling is best-effort after persistence succeeds.
        }
        do {
            try await dependencies.scheduleFollowUp(experiment, calendar)
        } catch {
            // Notification scheduling is best-effort after persistence succeeds.
        }

        return experiment
    }

    static func cancel(
        experiment: CompassExperiment,
        in context: ModelContext
    ) async throws {
        try await cancel(
            experiment: experiment,
            in: context,
            dependencies: .live
        )
    }

    static func cancel(
        experiment: CompassExperiment,
        in context: ModelContext,
        dependencies: Dependencies
    ) async throws {
        guard !context.hasChanges else {
            throw CompassExperimentCoordinatorError.unsavedChanges
        }
        let habit = try context.fetch(FetchDescriptor<Habit>())
            .first { $0.id == experiment.habitId }

        if experiment.cancelledAt != nil {
            try completeCancellationCleanup(
                experiment: experiment,
                habit: habit,
                in: context,
                dependencies: dependencies
            )
            return
        }

        guard experiment.reviewedAt == nil else {
            throw CompassExperimentCoordinatorError.experimentNotActive
        }

        let now = dependencies.now()

        experiment.verdict = .inconclusive
        experiment.reason = .cancelled
        experiment.cancelledAt = now
        if let habit {
            habit.isArchived = true
            habit.notificationsEnabled = false
            habit.updatedAt = now
        }

        do {
            try dependencies.save(context)
        } catch {
            context.rollback()
            throw error
        }

        try completeCancellationCleanup(
            experiment: experiment,
            habit: habit,
            in: context,
            dependencies: dependencies
        )
    }

    static func recordDecision(
        _ decision: ExperimentDecision,
        followUp: ExperimentFollowUp,
        for experiment: CompassExperiment,
        in context: ModelContext
    ) throws -> CompassLearning {
        try recordDecision(
            decision,
            followUp: followUp,
            for: experiment,
            in: context,
            dependencies: .live
        )
    }

    static func recordDecision(
        _ decision: ExperimentDecision,
        followUp: ExperimentFollowUp,
        for experiment: CompassExperiment,
        in context: ModelContext,
        dependencies: Dependencies
    ) throws -> CompassLearning {
        guard !context.hasChanges else {
            throw CompassExperimentCoordinatorError.unsavedChanges
        }
        guard experiment.cancelledAt == nil,
              followUp.reason != .experimentInProgress,
              followUp.reason != .invalidConfiguration,
              followUp.reason != .cancelled
        else {
            throw CompassExperimentCoordinatorError.experimentNotReviewable
        }

        let existingLearning = try context.fetch(FetchDescriptor<CompassLearning>())
            .first { $0.experimentId == experiment.id }
        let habit = try context.fetch(FetchDescriptor<Habit>())
            .first { $0.id == experiment.habitId }

        if let recordedDecision = experiment.decision {
            guard recordedDecision == decision else {
                throw CompassExperimentCoordinatorError.conflictingDecision
            }
            if let existingLearning {
                try completeIdempotentCleanup(
                    decision: decision,
                    experiment: experiment,
                    habit: habit,
                    in: context,
                    dependencies: dependencies
                )
                return existingLearning
            }
        } else if let existingLearning {
            guard existingLearning.decision == decision else {
                throw CompassExperimentCoordinatorError.conflictingDecision
            }
            try completeIdempotentCleanup(
                decision: decision,
                experiment: experiment,
                habit: habit,
                in: context,
                dependencies: dependencies
            )
            return existingLearning
        }

        let now = dependencies.now()
        let archivesHabit = decision == .tweak || decision == .stop

        experiment.verdict = followUp.verdict
        experiment.reason = followUp.reason
        experiment.decision = decision
        experiment.reviewedAt = now

        if archivesHabit, let habit {
            habit.isArchived = true
            habit.notificationsEnabled = false
            habit.updatedAt = now
        }

        let learning = CompassLearning(
            experimentId: experiment.id,
            patternKind: experiment.patternKind,
            verdict: followUp.verdict,
            decision: decision,
            title: learningTitle(for: followUp.verdict),
            summary: learningSummary(for: followUp.verdict),
            baselineMean: followUp.baselineOutcome.mean,
            experimentMean: followUp.experimentOutcome.mean,
            baselineSampleCount: followUp.baselineOutcome.sampleCount,
            experimentSampleCount: followUp.experimentOutcome.sampleCount,
            adherenceRate: followUp.adherenceRate,
            improvementDelta: followUp.improvementDelta,
            createdAt: now
        )
        context.insert(learning)

        do {
            try dependencies.save(context)
        } catch {
            context.rollback()
            throw error
        }

        if archivesHabit, let habit {
            dependencies.cancelHabit(habit)
        }
        dependencies.cancelFollowUp(experiment.id)
        return learning
    }
}

private extension CompassExperimentCoordinator {
    static let maximumTitleLength = 80
    static let maximumPlanTextLength = 240

    static func completeCancellationCleanup(
        experiment: CompassExperiment,
        habit: Habit?,
        in context: ModelContext,
        dependencies: Dependencies
    ) throws {
        var needsSave = false
        if let habit, !habit.isArchived || habit.notificationsEnabled {
            habit.isArchived = true
            habit.notificationsEnabled = false
            habit.updatedAt = dependencies.now()
            needsSave = true
        }

        if needsSave {
            do {
                try dependencies.save(context)
            } catch {
                context.rollback()
                throw error
            }
        }

        if let habit {
            dependencies.cancelHabit(habit)
        }
        dependencies.cancelFollowUp(experiment.id)
    }

    static func completeIdempotentCleanup(
        decision: ExperimentDecision,
        experiment: CompassExperiment,
        habit: Habit?,
        in context: ModelContext,
        dependencies: Dependencies
    ) throws {
        let archivesHabit = decision == .tweak || decision == .stop
        var needsSave = false

        if archivesHabit, let habit,
           !habit.isArchived || habit.notificationsEnabled {
            habit.isArchived = true
            habit.notificationsEnabled = false
            habit.updatedAt = dependencies.now()
            needsSave = true
        }

        if needsSave {
            do {
                try dependencies.save(context)
            } catch {
                context.rollback()
                throw error
            }
        }

        if archivesHabit, let habit {
            dependencies.cancelHabit(habit)
        }
        dependencies.cancelFollowUp(experiment.id)
    }

    static func isValid(
        _ plan: ApprovedCompassPlan,
        experimentStart: Date,
        experimentEnd: Date,
        calendar: Calendar
    ) -> Bool {
        guard isValid(plan.title, maximumLength: maximumTitleLength),
              isValid(plan.ifCue, maximumLength: maximumPlanTextLength),
              isValid(plan.thenAction, maximumLength: maximumPlanTextLength),
              isValid(plan.fallback, maximumLength: maximumPlanTextLength),
              (0..<1_440).contains(plan.scheduledTimeMinutes),
              plan.weekdayMask > 0,
              plan.weekdayMask & ~Habit.allDaysMask == 0,
              plan.durationDays == 7,
              plan.plannedOpportunityCount > 0
        else {
            return false
        }

        var scheduledOpportunities = 0
        var day = experimentStart
        while day < experimentEnd {
            let weekday = calendar.component(.weekday, from: day)
            if plan.weekdayMask & (1 << (weekday - 1)) != 0 {
                scheduledOpportunities += 1
            }
            guard let nextDay = calendar.date(byAdding: .day, value: 1, to: day) else {
                return false
            }
            day = nextDay
        }

        return scheduledOpportunities == plan.plannedOpportunityCount
    }

    static func isValid(_ value: String, maximumLength: Int) -> Bool {
        let trimmed = value.trimmed
        return !trimmed.isEmpty && trimmed.count <= maximumLength
    }

    static func outcomeDirection(for draft: GeneratedCompass) -> OutcomeDirection {
        switch draft.outcomeLogType {
        case .stress, .spending, .weight:
            .lowerIsBetter
        default:
            .higherIsBetter
        }
    }

    static func learningTitle(for verdict: ExperimentVerdict) -> String {
        switch verdict {
        case .promising:
            "Outdoor time and stress showed promise"
        case .notSupported:
            "Outdoor time and stress was not supported"
        case .inconclusive:
            "Outdoor time and stress needs more evidence"
        }
    }

    static func learningSummary(for verdict: ExperimentVerdict) -> String {
        switch verdict {
        case .promising:
            "This seven-day experiment met your meaningful-change threshold."
        case .notSupported:
            "This seven-day experiment did not meet your meaningful-change threshold."
        case .inconclusive:
            "This seven-day experiment did not produce enough evidence for a clear result."
        }
    }
}

private extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
