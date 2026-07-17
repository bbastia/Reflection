import SwiftData
import UserNotifications
import XCTest
@testable import LifeCompass

final class CompassPersistenceTests: XCTestCase {
    private enum TestError: Error {
        case fetchFailed
        case saveFailed
        case notificationFailed
    }

    @MainActor
    func testGeneratedCompassSurvivesContextRecreation() throws {
        let container = try inMemoryContainer()
        let firstContext = container.mainContext
        let supportingIDs = [uuid(1), uuid(2), uuid(3)]
        let counterIDs = [uuid(8), uuid(9)]
        let draft = makeDraft(
            supportingEvidenceLogIDs: supportingIDs,
            counterEvidenceLogIDs: counterIDs
        )

        firstContext.insert(draft)
        try firstContext.save()

        let recreatedContext = ModelContext(container)
        let restored = try XCTUnwrap(
            recreatedContext.fetch(FetchDescriptor<GeneratedCompass>()).first
        )

        XCTAssertEqual(restored.id, draft.id)
        XCTAssertEqual(restored.requestId, draft.requestId)
        XCTAssertEqual(restored.patternKind, .outdoorTimeAndStress)
        XCTAssertEqual(restored.hypothesis, "Outdoor time may be associated with lower stress.")
        XCTAssertEqual(restored.confidence, .medium)
        XCTAssertEqual(restored.caveat, "This is an association, not proof of cause.")
        XCTAssertEqual(restored.alternativeExplanation, "Workload may explain some of the change.")
        XCTAssertEqual(restored.supportingEvidenceLogIDs, supportingIDs)
        XCTAssertEqual(restored.counterEvidenceLogIDs, counterIDs)
        XCTAssertEqual(restored.experimentTitle, "Try an outdoor reset")
        XCTAssertEqual(restored.ifCue, "If lunch ends")
        XCTAssertEqual(restored.thenAction, "Then step outside for ten minutes")
        XCTAssertEqual(restored.fallback, "Stand by an open window for two minutes")
        XCTAssertEqual(restored.followUpQuestion, "Did the outdoor reset fit your day?")
        XCTAssertEqual(restored.durationDays, 7)
        XCTAssertEqual(restored.plannedOpportunityCount, 5)
        XCTAssertEqual(restored.outcomeLogType, .stress)
        XCTAssertEqual(restored.source, .live)
        XCTAssertTrue(restored.reflectionIncluded)
        XCTAssertEqual(restored.generatedAt, utcDate(day: 16, hour: 10))
    }

    @MainActor
    func testApprovalCreatesExactlyOneHabitAndExperimentAndDeletesDraft() async throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let approvalDate = utcDate(day: 16, hour: 15, minute: 45)
        let calendar = utcCalendar
        let draft = makeDraft()
        context.insert(draft)
        try context.save()

        var saveCount = 0
        let experiment = try await CompassExperimentCoordinator.approve(
            draft: draft,
            editedPlan: makePlan(
                scheduledTimeMinutes: 12 * 60 + 30,
                weekdayMask: 0b0010110,
                plannedOpportunityCount: 3
            ),
            in: context,
            calendar: calendar,
            dependencies: dependencies(
                now: approvalDate,
                save: { context in
                    saveCount += 1
                    try context.save()
                }
            )
        )

        let habits = try context.fetch(FetchDescriptor<Habit>())
        let experiments = try context.fetch(FetchDescriptor<CompassExperiment>())
        let drafts = try context.fetch(FetchDescriptor<GeneratedCompass>())

        XCTAssertEqual(saveCount, 1)
        XCTAssertEqual(habits.count, 1)
        XCTAssertEqual(experiments.count, 1)
        XCTAssertTrue(drafts.isEmpty)
        XCTAssertEqual(experiment.id, experiments[0].id)
        XCTAssertEqual(experiment.habitId, habits[0].id)
        XCTAssertEqual(habits[0].title, "Try an outdoor reset")
        XCTAssertEqual(habits[0].category, .mind)
        XCTAssertEqual(habits[0].routineTag, "Compass")
        XCTAssertEqual(habits[0].scheduledTimeMinutes, 12 * 60 + 30)
        XCTAssertEqual(habits[0].weekdayMask, 0b0010110)
        XCTAssertFalse(habits[0].notificationsEnabled)
        XCTAssertFalse(habits[0].isArchived)

        let experimentStart = calendar.startOfDay(for: approvalDate)
        let experimentEnd = try XCTUnwrap(
            calendar.date(byAdding: .day, value: 7, to: experimentStart)
        )
        let baselineStart = try XCTUnwrap(
            calendar.date(byAdding: .day, value: -7, to: experimentStart)
        )

        XCTAssertEqual(experiment.patternKind, .outdoorTimeAndStress)
        XCTAssertEqual(experiment.title, "Try an outdoor reset")
        XCTAssertEqual(experiment.ifCue, "If lunch ends")
        XCTAssertEqual(experiment.thenAction, "Then step outside for ten minutes")
        XCTAssertEqual(experiment.fallback, "Stand by an open window for two minutes")
        XCTAssertEqual(experiment.outcomeLogType, .stress)
        XCTAssertEqual(experiment.outcomeDirection, .lowerIsBetter)
        XCTAssertEqual(experiment.baselineStart, baselineStart)
        XCTAssertEqual(experiment.baselineEnd, experimentStart)
        XCTAssertEqual(experiment.experimentStart, experimentStart)
        XCTAssertEqual(experiment.experimentEnd, experimentEnd)
        XCTAssertEqual(experiment.plannedOpportunityCount, 3)
        XCTAssertEqual(experiment.minimumMeaningfulChange, 0.5, accuracy: 0.001)
        XCTAssertTrue(experiment.isActive)
        XCTAssertNil(experiment.verdict)
        XCTAssertNil(experiment.reason)
        XCTAssertNil(experiment.decision)
        XCTAssertNil(experiment.reviewedAt)
        XCTAssertNil(experiment.cancelledAt)
        XCTAssertEqual(experiment.createdAt, approvalDate)

        let evaluation = experiment.evaluationInput
        XCTAssertEqual(evaluation.actionHabitId, habits[0].id)
        XCTAssertEqual(evaluation.outcomeLogType, .stress)
        XCTAssertEqual(evaluation.outcomeDirection, .lowerIsBetter)
        XCTAssertEqual(
            evaluation.baselineWindow,
            DateInterval(start: baselineStart, end: experimentStart)
        )
        XCTAssertEqual(
            evaluation.experimentWindow,
            DateInterval(start: experimentStart, end: experimentEnd)
        )
        XCTAssertEqual(evaluation.plannedOpportunityCount, 3)
        XCTAssertEqual(evaluation.minimumMeaningfulChange, 0.5, accuracy: 0.001)
        XCTAssertFalse(evaluation.wasCancelled)
    }

    @MainActor
    func testApprovalRollbackLeavesDraftWhenSaveFails() async throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let draft = makeDraft()
        context.insert(draft)
        try context.save()
        var requestedPermission = false

        do {
            _ = try await CompassExperimentCoordinator.approve(
                draft: draft,
                editedPlan: makePlan(notificationOptIn: true),
                in: context,
                calendar: utcCalendar,
                dependencies: dependencies(
                    now: utcDate(day: 16),
                    save: { _ in throw TestError.saveFailed },
                    requestAuthorization: {
                        requestedPermission = true
                        return true
                    }
                )
            )
            XCTFail("Expected approval to fail")
        } catch TestError.saveFailed {
            // Expected.
        } catch {
            XCTFail("Unexpected error: \(error)")
        }

        XCTAssertEqual(try context.fetch(FetchDescriptor<GeneratedCompass>()).count, 1)
        XCTAssertTrue(try context.fetch(FetchDescriptor<Habit>()).isEmpty)
        XCTAssertTrue(try context.fetch(FetchDescriptor<CompassExperiment>()).isEmpty)
        XCTAssertFalse(requestedPermission)
    }

    @MainActor
    func testApprovalRejectsDirtyContextWithoutDiscardingUnrelatedChanges() async throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let draft = makeDraft()
        context.insert(draft)
        try context.save()

        let unrelatedHabit = Habit(
            title: "Unrelated unsaved habit",
            category: .growth,
            scheduledTimeMinutes: 18 * 60,
            notificationsEnabled: false
        )
        context.insert(unrelatedHabit)
        XCTAssertTrue(context.hasChanges)

        do {
            _ = try await CompassExperimentCoordinator.approve(
                draft: draft,
                editedPlan: makePlan(),
                in: context,
                calendar: utcCalendar,
                dependencies: dependencies(now: utcDate(day: 16))
            )
            XCTFail("Expected approval to reject a dirty context")
        } catch let error as CompassExperimentCoordinatorError {
            XCTAssertEqual(error, .unsavedChanges)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }

        XCTAssertTrue(context.hasChanges)
        XCTAssertEqual(try context.fetch(FetchDescriptor<GeneratedCompass>()).count, 1)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Habit>()).count, 1)
        XCTAssertEqual(unrelatedHabit.title, "Unrelated unsaved habit")
        XCTAssertTrue(try context.fetch(FetchDescriptor<CompassExperiment>()).isEmpty)
    }

    @MainActor
    func testApprovalRejectsSecondActiveExperiment() async throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let draft = makeDraft()
        let existingHabit = makeHabit(id: uuid(30))
        let existingExperiment = makeExperiment(habitId: existingHabit.id)
        context.insert(draft)
        context.insert(existingHabit)
        context.insert(existingExperiment)
        try context.save()
        var saveCount = 0

        do {
            _ = try await CompassExperimentCoordinator.approve(
                draft: draft,
                editedPlan: makePlan(),
                in: context,
                calendar: utcCalendar,
                dependencies: dependencies(
                    now: utcDate(day: 16),
                    save: { context in
                        saveCount += 1
                        try context.save()
                    }
                )
            )
            XCTFail("Expected a second active experiment to be rejected")
        } catch let error as CompassExperimentCoordinatorError {
            XCTAssertEqual(error, .activeExperimentExists)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }

        XCTAssertEqual(saveCount, 0)
        XCTAssertEqual(try context.fetch(FetchDescriptor<GeneratedCompass>()).count, 1)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Habit>()).count, 1)
        XCTAssertEqual(try context.fetch(FetchDescriptor<CompassExperiment>()).count, 1)
    }

    @MainActor
    func testApprovalValidatesBoundedPlanScheduleDurationAndOpportunityCount() async throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let draft = makeDraft()
        context.insert(draft)
        try context.save()

        let invalidPlans = [
            makePlan(title: "   "),
            makePlan(title: String(repeating: "x", count: 81)),
            makePlan(ifCue: ""),
            makePlan(thenAction: String(repeating: "x", count: 241)),
            makePlan(fallback: "\n"),
            makePlan(scheduledTimeMinutes: -1),
            makePlan(scheduledTimeMinutes: 1_440),
            makePlan(weekdayMask: 0),
            makePlan(weekdayMask: 0b10000000),
            makePlan(durationDays: 6),
            makePlan(plannedOpportunityCount: 6)
        ]

        for plan in invalidPlans {
            do {
                _ = try await CompassExperimentCoordinator.approve(
                    draft: draft,
                    editedPlan: plan,
                    in: context,
                    calendar: utcCalendar,
                    dependencies: dependencies(now: utcDate(day: 16))
                )
                XCTFail("Expected invalid plan to be rejected: \(plan)")
            } catch let error as CompassExperimentCoordinatorError {
                XCTAssertEqual(error, .invalidPlan)
            } catch {
                XCTFail("Unexpected error: \(error)")
            }
        }

        XCTAssertEqual(try context.fetch(FetchDescriptor<GeneratedCompass>()).count, 1)
        XCTAssertTrue(try context.fetch(FetchDescriptor<Habit>()).isEmpty)
        XCTAssertTrue(try context.fetch(FetchDescriptor<CompassExperiment>()).isEmpty)
    }

    @MainActor
    func testApprovalRequestsAndSchedulesNotificationsOnlyAfterSave() async throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let draft = makeDraft()
        context.insert(draft)
        try context.save()
        var events: [String] = []

        _ = try await CompassExperimentCoordinator.approve(
            draft: draft,
            editedPlan: makePlan(notificationOptIn: true),
            in: context,
            calendar: utcCalendar,
            dependencies: dependencies(
                now: utcDate(day: 16),
                save: { context in
                    events.append("save")
                    try context.save()
                },
                requestAuthorization: {
                    events.append("permission")
                    return true
                },
                scheduleHabit: { _ in
                    events.append("habit")
                },
                scheduleFollowUp: { _, _ in
                    events.append("follow-up")
                }
            )
        )

        XCTAssertEqual(events, ["save", "permission", "habit", "follow-up"])
    }

    @MainActor
    func testApprovalPermissionDenialDoesNotUndoPersistenceOrSchedule() async throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let draft = makeDraft()
        context.insert(draft)
        try context.save()
        var events: [String] = []

        _ = try await CompassExperimentCoordinator.approve(
            draft: draft,
            editedPlan: makePlan(notificationOptIn: true),
            in: context,
            calendar: utcCalendar,
            dependencies: dependencies(
                now: utcDate(day: 16),
                save: { context in
                    events.append("save")
                    try context.save()
                },
                requestAuthorization: {
                    events.append("permission")
                    return false
                },
                scheduleHabit: { _ in events.append("habit") },
                scheduleFollowUp: { _, _ in events.append("follow-up") }
            )
        )

        XCTAssertEqual(events, ["save", "permission"])
        XCTAssertTrue(try context.fetch(FetchDescriptor<GeneratedCompass>()).isEmpty)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Habit>()).count, 1)
        XCTAssertEqual(try context.fetch(FetchDescriptor<CompassExperiment>()).count, 1)
    }

    @MainActor
    func testApprovalNotificationFailureDoesNotUndoPersistence() async throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let draft = makeDraft()
        context.insert(draft)
        try context.save()
        var attemptedFollowUp = false

        _ = try await CompassExperimentCoordinator.approve(
            draft: draft,
            editedPlan: makePlan(notificationOptIn: true),
            in: context,
            calendar: utcCalendar,
            dependencies: dependencies(
                now: utcDate(day: 16),
                requestAuthorization: { true },
                scheduleHabit: { _ in throw TestError.notificationFailed },
                scheduleFollowUp: { _, _ in
                    attemptedFollowUp = true
                    throw TestError.notificationFailed
                }
            )
        )

        XCTAssertTrue(attemptedFollowUp)
        XCTAssertTrue(try context.fetch(FetchDescriptor<GeneratedCompass>()).isEmpty)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Habit>()).count, 1)
        XCTAssertEqual(try context.fetch(FetchDescriptor<CompassExperiment>()).count, 1)
    }

    @MainActor
    func testCancellationArchivesExperimentHabitAndCancelsReview() async throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let habit = makeHabit()
        let experiment = makeExperiment(habitId: habit.id)
        context.insert(habit)
        context.insert(experiment)
        try context.save()
        var events: [String] = []
        let cancellationDate = utcDate(day: 18, hour: 11)

        try await CompassExperimentCoordinator.cancel(
            experiment: experiment,
            in: context,
            dependencies: dependencies(
                now: cancellationDate,
                save: { context in
                    events.append("save")
                    try context.save()
                },
                cancelHabit: { cancelledHabit in
                    events.append("habit:\(cancelledHabit.id.uuidString)")
                },
                cancelFollowUp: { experimentID in
                    events.append("follow-up:\(experimentID.uuidString)")
                }
            )
        )

        XCTAssertEqual(experiment.verdict, .inconclusive)
        XCTAssertEqual(experiment.reason, .cancelled)
        XCTAssertEqual(experiment.cancelledAt, cancellationDate)
        XCTAssertFalse(experiment.isActive)
        XCTAssertTrue(habit.isArchived)
        XCTAssertFalse(habit.notificationsEnabled)
        XCTAssertEqual(habit.updatedAt, cancellationDate)
        XCTAssertEqual(
            events,
            [
                "save",
                "habit:\(habit.id.uuidString)",
                "follow-up:\(experiment.id.uuidString)"
            ]
        )
    }

    @MainActor
    func testCancellationWithoutLinkedHabitStillPersistsAndCancelsReview() async throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let experiment = makeExperiment(habitId: uuid(99))
        context.insert(experiment)
        try context.save()
        var cancelledExperimentID: UUID?

        try await CompassExperimentCoordinator.cancel(
            experiment: experiment,
            in: context,
            dependencies: dependencies(
                now: utcDate(day: 18),
                cancelFollowUp: { cancelledExperimentID = $0 }
            )
        )

        XCTAssertEqual(experiment.reason, .cancelled)
        XCTAssertEqual(cancelledExperimentID, experiment.id)
    }

    @MainActor
    func testCancellationRejectsReviewedExperimentWithoutOverwritingResult() async throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let habit = makeHabit()
        let experiment = makeExperiment(habitId: habit.id)
        let reviewedAt = utcDate(day: 24)
        experiment.verdict = .promising
        experiment.reason = .meaningfulImprovement
        experiment.decision = .keep
        experiment.reviewedAt = reviewedAt
        context.insert(habit)
        context.insert(experiment)
        try context.save()
        var events: [String] = []

        do {
            try await CompassExperimentCoordinator.cancel(
                experiment: experiment,
                in: context,
                dependencies: dependencies(
                    now: utcDate(day: 25),
                    save: { _ in events.append("save") },
                    cancelHabit: { _ in events.append("habit") },
                    cancelFollowUp: { _ in events.append("follow-up") }
                )
            )
            XCTFail("Expected reviewed experiment cancellation to be rejected")
        } catch let error as CompassExperimentCoordinatorError {
            XCTAssertEqual(error, .experimentNotActive)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }

        XCTAssertEqual(experiment.verdict, .promising)
        XCTAssertEqual(experiment.reason, .meaningfulImprovement)
        XCTAssertEqual(experiment.decision, .keep)
        XCTAssertEqual(experiment.reviewedAt, reviewedAt)
        XCTAssertNil(experiment.cancelledAt)
        XCTAssertFalse(habit.isArchived)
        XCTAssertTrue(habit.notificationsEnabled)
        XCTAssertTrue(events.isEmpty)
    }

    @MainActor
    func testCancellationRejectsDirtyContextWithoutDiscardingUnrelatedChanges() async throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let habit = makeHabit()
        let experiment = makeExperiment(habitId: habit.id)
        context.insert(habit)
        context.insert(experiment)
        try context.save()

        let unrelatedAction = DailyAction(
            title: "Unrelated unsaved action",
            category: .growth,
            date: utcDate(day: 18)
        )
        context.insert(unrelatedAction)
        var cancelledNotifications = false

        do {
            try await CompassExperimentCoordinator.cancel(
                experiment: experiment,
                in: context,
                dependencies: dependencies(
                    now: utcDate(day: 18),
                    cancelHabit: { _ in cancelledNotifications = true },
                    cancelFollowUp: { _ in cancelledNotifications = true }
                )
            )
            XCTFail("Expected cancellation to reject a dirty context")
        } catch let error as CompassExperimentCoordinatorError {
            XCTAssertEqual(error, .unsavedChanges)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }

        XCTAssertTrue(context.hasChanges)
        XCTAssertTrue(experiment.isActive)
        XCTAssertFalse(habit.isArchived)
        XCTAssertEqual(try context.fetch(FetchDescriptor<DailyAction>()).count, 1)
        XCTAssertFalse(cancelledNotifications)
    }

    @MainActor
    func testCancellationRollbackPreservesActiveStateWhenSaveFails() async throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let habit = makeHabit()
        let experiment = makeExperiment(habitId: habit.id)
        context.insert(habit)
        context.insert(experiment)
        try context.save()
        var cancelledNotifications = false

        do {
            try await CompassExperimentCoordinator.cancel(
                experiment: experiment,
                in: context,
                dependencies: dependencies(
                    now: utcDate(day: 18),
                    save: { _ in throw TestError.saveFailed },
                    cancelHabit: { _ in cancelledNotifications = true },
                    cancelFollowUp: { _ in cancelledNotifications = true }
                )
            )
            XCTFail("Expected cancellation save failure")
        } catch TestError.saveFailed {
            // Expected.
        } catch {
            XCTFail("Unexpected error: \(error)")
        }

        let restoredExperiment = try XCTUnwrap(
            context.fetch(FetchDescriptor<CompassExperiment>()).first
        )
        let restoredHabit = try XCTUnwrap(
            context.fetch(FetchDescriptor<Habit>()).first
        )
        XCTAssertTrue(restoredExperiment.isActive)
        XCTAssertNil(restoredExperiment.verdict)
        XCTAssertNil(restoredExperiment.reason)
        XCTAssertNil(restoredExperiment.cancelledAt)
        XCTAssertFalse(restoredHabit.isArchived)
        XCTAssertTrue(restoredHabit.notificationsEnabled)
        XCTAssertFalse(cancelledNotifications)
    }

    @MainActor
    func testRepeatedCancellationPreservesResultAndRepeatsNotificationCleanup() async throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let habit = makeHabit()
        let experiment = makeExperiment(habitId: habit.id)
        context.insert(habit)
        context.insert(experiment)
        try context.save()
        var saveCount = 0
        var events: [String] = []

        try await CompassExperimentCoordinator.cancel(
            experiment: experiment,
            in: context,
            dependencies: dependencies(
                now: utcDate(day: 18),
                save: { context in
                    saveCount += 1
                    try context.save()
                },
                cancelHabit: { _ in events.append("habit") },
                cancelFollowUp: { _ in events.append("follow-up") }
            )
        )
        let originalCancelledAt = experiment.cancelledAt
        events.removeAll()

        try await CompassExperimentCoordinator.cancel(
            experiment: experiment,
            in: context,
            dependencies: dependencies(
                now: utcDate(day: 19),
                save: { context in
                    saveCount += 1
                    try context.save()
                },
                cancelHabit: { _ in events.append("habit") },
                cancelFollowUp: { _ in events.append("follow-up") }
            )
        )

        XCTAssertEqual(saveCount, 1)
        XCTAssertEqual(experiment.cancelledAt, originalCancelledAt)
        XCTAssertEqual(experiment.verdict, .inconclusive)
        XCTAssertEqual(experiment.reason, .cancelled)
        XCTAssertEqual(events, ["habit", "follow-up"])
    }

    @MainActor
    func testFollowUpDecisionCreatesOneLearning() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let habit = makeHabit()
        let experiment = makeExperiment(habitId: habit.id)
        context.insert(habit)
        context.insert(experiment)
        try context.save()
        var saveCount = 0
        let reviewDate = utcDate(day: 24, hour: 9)
        let followUp = makeFollowUp()
        let testDependencies = dependencies(
            now: reviewDate,
            save: { context in
                saveCount += 1
                try context.save()
            }
        )

        let first = try CompassExperimentCoordinator.recordDecision(
            .keep,
            followUp: followUp,
            for: experiment,
            in: context,
            dependencies: testDependencies
        )
        let repeated = try CompassExperimentCoordinator.recordDecision(
            .keep,
            followUp: followUp,
            for: experiment,
            in: context,
            dependencies: testDependencies
        )

        let learnings = try context.fetch(FetchDescriptor<CompassLearning>())
        XCTAssertEqual(saveCount, 1)
        XCTAssertEqual(learnings.count, 1)
        XCTAssertEqual(first.id, repeated.id)
        XCTAssertEqual(first.id, learnings[0].id)
        XCTAssertEqual(first.experimentId, experiment.id)
        XCTAssertEqual(first.patternKind, .outdoorTimeAndStress)
        XCTAssertEqual(first.verdict, .promising)
        XCTAssertEqual(first.decision, .keep)
        XCTAssertEqual(first.title, "Outdoor time and stress showed promise")
        XCTAssertEqual(
            first.summary,
            "This seven-day experiment met your meaningful-change threshold."
        )
        XCTAssertEqual(first.baselineMean, 7.2)
        XCTAssertEqual(first.experimentMean, 5.8)
        XCTAssertEqual(first.baselineSampleCount, 5)
        XCTAssertEqual(first.experimentSampleCount, 5)
        XCTAssertEqual(first.adherenceRate, 0.8, accuracy: 0.001)
        XCTAssertEqual(first.improvementDelta, 1.4)
        XCTAssertEqual(first.createdAt, reviewDate)
        XCTAssertEqual(experiment.verdict, .promising)
        XCTAssertEqual(experiment.reason, .meaningfulImprovement)
        XCTAssertEqual(experiment.decision, .keep)
        XCTAssertEqual(experiment.reviewedAt, reviewDate)
        XCTAssertFalse(experiment.isActive)
        XCTAssertFalse(habit.isArchived)

        XCTAssertThrowsError(
            try CompassExperimentCoordinator.recordDecision(
                .stop,
                followUp: followUp,
                for: experiment,
                in: context,
                dependencies: testDependencies
            )
        ) { error in
            XCTAssertEqual(
                error as? CompassExperimentCoordinatorError,
                .conflictingDecision
            )
        }
        XCTAssertEqual(try context.fetch(FetchDescriptor<CompassLearning>()).count, 1)
        XCTAssertEqual(experiment.decision, .keep)
    }

    @MainActor
    func testDecisionRejectsCancelledAndOtherwiseNonReviewableExperiments() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let habit = makeHabit()
        let experiment = makeExperiment(habitId: habit.id)
        context.insert(habit)
        context.insert(experiment)
        try context.save()

        let blockedReasons: [ExperimentVerdictReason] = [
            .experimentInProgress,
            .invalidConfiguration,
            .cancelled
        ]
        for reason in blockedReasons {
            XCTAssertThrowsError(
                try CompassExperimentCoordinator.recordDecision(
                    .keep,
                    followUp: makeFollowUp(verdict: .inconclusive, reason: reason),
                    for: experiment,
                    in: context,
                    dependencies: dependencies(now: utcDate(day: 24))
                )
            ) { error in
                XCTAssertEqual(
                    error as? CompassExperimentCoordinatorError,
                    .experimentNotReviewable
                )
            }
        }

        experiment.cancelledAt = utcDate(day: 20)
        try context.save()
        XCTAssertThrowsError(
            try CompassExperimentCoordinator.recordDecision(
                .keep,
                followUp: makeFollowUp(),
                for: experiment,
                in: context,
                dependencies: dependencies(now: utcDate(day: 24))
            )
        ) { error in
            XCTAssertEqual(
                error as? CompassExperimentCoordinatorError,
                .experimentNotReviewable
            )
        }

        XCTAssertNil(experiment.decision)
        XCTAssertNil(experiment.reviewedAt)
        XCTAssertTrue(try context.fetch(FetchDescriptor<CompassLearning>()).isEmpty)
    }

    @MainActor
    func testIdempotentStopDecisionRepairsHabitAndRepeatsNotificationCleanup() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let habit = makeHabit()
        let experiment = makeExperiment(habitId: habit.id)
        context.insert(habit)
        context.insert(experiment)
        try context.save()
        var saveCount = 0
        var cancelledHabitIDs: [UUID] = []
        var cancelledFollowUpIDs: [UUID] = []
        let testDependencies = dependencies(
            now: utcDate(day: 24),
            save: { context in
                saveCount += 1
                try context.save()
            },
            cancelHabit: { cancelledHabitIDs.append($0.id) },
            cancelFollowUp: { cancelledFollowUpIDs.append($0) }
        )

        let first = try CompassExperimentCoordinator.recordDecision(
            .stop,
            followUp: makeFollowUp(verdict: .notSupported, reason: .belowMeaningfulChange),
            for: experiment,
            in: context,
            dependencies: testDependencies
        )

        habit.isArchived = false
        habit.notificationsEnabled = true
        try context.save()
        cancelledHabitIDs.removeAll()
        cancelledFollowUpIDs.removeAll()

        let repeated = try CompassExperimentCoordinator.recordDecision(
            .stop,
            followUp: makeFollowUp(verdict: .notSupported, reason: .belowMeaningfulChange),
            for: experiment,
            in: context,
            dependencies: testDependencies
        )

        XCTAssertEqual(first.id, repeated.id)
        XCTAssertEqual(try context.fetch(FetchDescriptor<CompassLearning>()).count, 1)
        XCTAssertEqual(saveCount, 2)
        XCTAssertTrue(habit.isArchived)
        XCTAssertFalse(habit.notificationsEnabled)
        XCTAssertEqual(cancelledHabitIDs, [habit.id])
        XCTAssertEqual(cancelledFollowUpIDs, [experiment.id])
    }

    @MainActor
    func testDecisionRejectsDirtyContextWithoutDiscardingUnrelatedChanges() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let habit = makeHabit()
        let experiment = makeExperiment(habitId: habit.id)
        context.insert(habit)
        context.insert(experiment)
        try context.save()

        let unrelatedAction = DailyAction(
            title: "Unrelated unsaved action",
            category: .growth,
            date: utcDate(day: 24)
        )
        context.insert(unrelatedAction)
        var cancelledNotifications = false

        XCTAssertThrowsError(
            try CompassExperimentCoordinator.recordDecision(
                .keep,
                followUp: makeFollowUp(),
                for: experiment,
                in: context,
                dependencies: dependencies(
                    now: utcDate(day: 24),
                    cancelHabit: { _ in cancelledNotifications = true },
                    cancelFollowUp: { _ in cancelledNotifications = true }
                )
            )
        ) { error in
            XCTAssertEqual(
                error as? CompassExperimentCoordinatorError,
                .unsavedChanges
            )
        }

        XCTAssertTrue(context.hasChanges)
        XCTAssertTrue(experiment.isActive)
        XCTAssertNil(experiment.decision)
        XCTAssertEqual(try context.fetch(FetchDescriptor<DailyAction>()).count, 1)
        XCTAssertTrue(try context.fetch(FetchDescriptor<CompassLearning>()).isEmpty)
        XCTAssertFalse(cancelledNotifications)
    }

    @MainActor
    func testDecisionRollbackPreservesExperimentAndHabitWhenSaveFails() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let habit = makeHabit()
        let experiment = makeExperiment(habitId: habit.id)
        context.insert(habit)
        context.insert(experiment)
        try context.save()
        var cancelledNotifications = false

        XCTAssertThrowsError(
            try CompassExperimentCoordinator.recordDecision(
                .stop,
                followUp: makeFollowUp(verdict: .notSupported, reason: .belowMeaningfulChange),
                for: experiment,
                in: context,
                dependencies: dependencies(
                    now: utcDate(day: 24),
                    save: { _ in throw TestError.saveFailed },
                    cancelHabit: { _ in cancelledNotifications = true },
                    cancelFollowUp: { _ in cancelledNotifications = true }
                )
            )
        ) { error in
            guard case TestError.saveFailed = error else {
                return XCTFail("Unexpected error: \(error)")
            }
        }

        let restoredExperiment = try XCTUnwrap(
            context.fetch(FetchDescriptor<CompassExperiment>()).first
        )
        let restoredHabit = try XCTUnwrap(
            context.fetch(FetchDescriptor<Habit>()).first
        )
        XCTAssertTrue(restoredExperiment.isActive)
        XCTAssertNil(restoredExperiment.verdict)
        XCTAssertNil(restoredExperiment.reason)
        XCTAssertNil(restoredExperiment.decision)
        XCTAssertNil(restoredExperiment.reviewedAt)
        XCTAssertFalse(restoredHabit.isArchived)
        XCTAssertTrue(restoredHabit.notificationsEnabled)
        XCTAssertTrue(try context.fetch(FetchDescriptor<CompassLearning>()).isEmpty)
        XCTAssertFalse(cancelledNotifications)
    }

    @MainActor
    func testTweakAndStopArchiveHabitWhileCollectMoreLeavesItActive() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let tweakHabit = makeHabit(id: uuid(41))
        let tweakExperiment = makeExperiment(id: uuid(42), habitId: tweakHabit.id)
        let collectHabit = makeHabit(id: uuid(43))
        let collectExperiment = makeExperiment(id: uuid(44), habitId: collectHabit.id)
        let stopHabit = makeHabit(id: uuid(45))
        let stopExperiment = makeExperiment(id: uuid(46), habitId: stopHabit.id)
        [tweakHabit, collectHabit, stopHabit].forEach(context.insert)
        [tweakExperiment, collectExperiment, stopExperiment].forEach(context.insert)
        try context.save()
        var cancelledHabitIDs: [UUID] = []
        let testDependencies = dependencies(
            now: utcDate(day: 24),
            cancelHabit: { cancelledHabitIDs.append($0.id) }
        )

        _ = try CompassExperimentCoordinator.recordDecision(
            .tweak,
            followUp: makeFollowUp(),
            for: tweakExperiment,
            in: context,
            dependencies: testDependencies
        )
        _ = try CompassExperimentCoordinator.recordDecision(
            .collectMore,
            followUp: makeFollowUp(verdict: .inconclusive, reason: .insufficientExperimentOutcomes),
            for: collectExperiment,
            in: context,
            dependencies: testDependencies
        )
        _ = try CompassExperimentCoordinator.recordDecision(
            .stop,
            followUp: makeFollowUp(verdict: .notSupported, reason: .belowMeaningfulChange),
            for: stopExperiment,
            in: context,
            dependencies: testDependencies
        )

        XCTAssertTrue(tweakHabit.isArchived)
        XCTAssertFalse(tweakHabit.notificationsEnabled)
        XCTAssertFalse(collectHabit.isArchived)
        XCTAssertTrue(collectHabit.notificationsEnabled)
        XCTAssertTrue(stopHabit.isArchived)
        XCTAssertFalse(stopHabit.notificationsEnabled)
        XCTAssertEqual(Set(cancelledHabitIDs), Set([tweakHabit.id, stopHabit.id]))
        XCTAssertEqual(collectExperiment.decision, .collectMore)
        XCTAssertNotNil(collectExperiment.reviewedAt)
        XCTAssertFalse(collectExperiment.isActive)
    }

    @MainActor
    func testNotificationFollowUpRequestIsOneShotAtNineLocalTime() {
        let experiment = makeExperiment(
            id: uuid(60),
            habitId: uuid(61),
            experimentEnd: utcDate(day: 23)
        )

        let request = NotificationService.makeFollowUpRequest(
            for: experiment,
            calendar: utcCalendar
        )
        let trigger = request.trigger as? UNCalendarNotificationTrigger

        XCTAssertEqual(
            request.identifier,
            "compass.followup.\(experiment.id.uuidString)"
        )
        XCTAssertEqual(
            request.content.userInfo["compassExperimentId"] as? String,
            experiment.id.uuidString
        )
        XCTAssertEqual(trigger?.repeats, false)
        XCTAssertEqual(trigger?.dateComponents.year, 2026)
        XCTAssertEqual(trigger?.dateComponents.month, 7)
        XCTAssertEqual(trigger?.dateComponents.day, 23)
        XCTAssertEqual(trigger?.dateComponents.hour, 9)
        XCTAssertEqual(trigger?.dateComponents.minute, 0)
    }

    @MainActor
    func testEvaluationInputNormalizesCorruptReversedWindows() {
        let experiment = makeExperiment(habitId: uuid(70))
        experiment.baselineStart = utcDate(day: 16)
        experiment.baselineEnd = utcDate(day: 9)
        experiment.experimentStart = utcDate(day: 23)
        experiment.experimentEnd = utcDate(day: 16)

        let evaluation = experiment.evaluationInput

        XCTAssertEqual(evaluation.baselineWindow.start, utcDate(day: 16))
        XCTAssertEqual(evaluation.baselineWindow.duration, 0)
        XCTAssertEqual(evaluation.experimentWindow.start, utcDate(day: 23))
        XCTAssertEqual(evaluation.experimentWindow.duration, 0)
    }

    func testManagedNotificationFilteringIncludesHabitAndCompassFollowUpOnly() {
        XCTAssertEqual(
            NotificationService.managedNotificationIdentifiers(
                from: [
                    "other.notification",
                    "compass.followup.\(uuid(80).uuidString)",
                    "habit.\(uuid(81).uuidString).2"
                ]
            ),
            [
                "compass.followup.\(uuid(80).uuidString)",
                "habit.\(uuid(81).uuidString).2"
            ]
        )
    }

    func testNotificationSchedulingAllowsAuthorizedProvisionalAndEphemeralStatus() {
        XCTAssertTrue(NotificationService.canSchedule(for: .authorized))
        XCTAssertTrue(NotificationService.canSchedule(for: .provisional))
        XCTAssertTrue(NotificationService.canSchedule(for: .ephemeral))
        XCTAssertFalse(NotificationService.canSchedule(for: .notDetermined))
        XCTAssertFalse(NotificationService.canSchedule(for: .denied))
    }

    @MainActor
    func testResetAllDataDeletesCompassModels() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let habit = makeHabit()
        let experiment = makeExperiment(habitId: habit.id)
        let draft = makeDraft()
        let learning = CompassLearning(
            experimentId: experiment.id,
            patternKind: .outdoorTimeAndStress,
            verdict: .promising,
            decision: .keep,
            title: "Outdoor time and stress showed promise",
            summary: "This seven-day experiment met your meaningful-change threshold.",
            baselineMean: 7.2,
            experimentMean: 5.8,
            baselineSampleCount: 5,
            experimentSampleCount: 5,
            adherenceRate: 0.8,
            improvementDelta: 1.4,
            createdAt: utcDate(day: 24)
        )
        context.insert(habit)
        context.insert(experiment)
        context.insert(draft)
        context.insert(learning)
        try context.save()
        var cancelledManagedNotifications = false

        try SampleDataService.resetAllData(
            in: context,
            cancelNotifications: {
                cancelledManagedNotifications = true
            }
        )

        XCTAssertTrue(cancelledManagedNotifications)
        XCTAssertTrue(try context.fetch(FetchDescriptor<GeneratedCompass>()).isEmpty)
        XCTAssertTrue(try context.fetch(FetchDescriptor<CompassExperiment>()).isEmpty)
        XCTAssertTrue(try context.fetch(FetchDescriptor<CompassLearning>()).isEmpty)
        XCTAssertTrue(try context.fetch(FetchDescriptor<Habit>()).isEmpty)
    }

    @MainActor
    func testResetAllDataRollbackKeepsModelsAndNotificationsWhenSaveFails() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let habit = makeHabit()
        let experiment = makeExperiment(habitId: habit.id)
        let draft = makeDraft()
        context.insert(habit)
        context.insert(experiment)
        context.insert(draft)
        try context.save()
        var cancelledManagedNotifications = false

        XCTAssertThrowsError(
            try SampleDataService.resetAllData(
                in: context,
                save: { _ in throw TestError.saveFailed },
                cancelNotifications: {
                    cancelledManagedNotifications = true
                }
            )
        ) { error in
            guard case TestError.saveFailed = error else {
                return XCTFail("Unexpected error: \(error)")
            }
        }

        XCTAssertEqual(try context.fetch(FetchDescriptor<GeneratedCompass>()).count, 1)
        XCTAssertEqual(try context.fetch(FetchDescriptor<CompassExperiment>()).count, 1)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Habit>()).count, 1)
        XCTAssertFalse(cancelledManagedNotifications)
    }

    @MainActor
    func testResetAllDataPropagatesModelFetchFailureBeforeNotificationCleanup() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let goal = Goal(
            title: "Keep me",
            category: .growth,
            goalType: .numeric,
            currentValue: 0,
            targetValue: 1,
            startValue: 0,
            unit: "",
            deadline: utcDate(day: 30)
        )
        context.insert(goal)
        try context.save()
        var cancelledManagedNotifications = false

        XCTAssertThrowsError(
            try SampleDataService.resetAllData(
                in: context,
                deleteModels: { _ in throw TestError.fetchFailed },
                cancelNotifications: {
                    cancelledManagedNotifications = true
                }
            )
        ) { error in
            guard case TestError.fetchFailed = error else {
                return XCTFail("Unexpected error: \(error)")
            }
        }

        XCTAssertEqual(try context.fetch(FetchDescriptor<Goal>()).count, 1)
        XCTAssertFalse(cancelledManagedNotifications)
    }

    @MainActor
    func testJudgeDemoSeedsEligibleEvidenceWithoutPreloadingAIAnswer() throws {
        let container = try inMemoryContainer()
        let context = container.mainContext
        let now = utcDate(day: 17, hour: 12)
        var cancelledManagedNotifications = false

        try SampleDataService.loadJudgeDemo(
            in: context,
            now: now,
            cancelNotifications: {
                cancelledManagedNotifications = true
            }
        )

        let logs = try context.fetch(FetchDescriptor<DailyLog>())
        let calendar = Calendar.current
        let end = calendar.date(
            byAdding: .day,
            value: 1,
            to: calendar.startOfDay(for: now)
        )!
        let start = calendar.date(byAdding: .day, value: -28, to: end)!
        let candidate = CompassLoopEngine.outdoorTimeStressCandidate(
            from: logs,
            window: DateInterval(start: start, end: end),
            calendar: calendar
        )

        XCTAssertTrue(cancelledManagedNotifications)
        XCTAssertTrue(CompassLoopEngine.validateEvidence(for: candidate).isEligible)
        XCTAssertGreaterThanOrEqual(candidate.exposedOutcome.sampleCount, 3)
        XCTAssertGreaterThanOrEqual(candidate.comparisonOutcome.sampleCount, 3)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Reflection>()).count, 1)
        XCTAssertTrue(try context.fetch(FetchDescriptor<GeneratedCompass>()).isEmpty)
        XCTAssertTrue(try context.fetch(FetchDescriptor<CompassExperiment>()).isEmpty)
        XCTAssertTrue(try context.fetch(FetchDescriptor<CompassLearning>()).isEmpty)
    }
}

private extension CompassPersistenceTests {
    var utcCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    func utcDate(
        day: Int,
        hour: Int = 0,
        minute: Int = 0
    ) -> Date {
        utcCalendar.date(
            from: DateComponents(
                year: 2026,
                month: 7,
                day: day,
                hour: hour,
                minute: minute
            )
        )!
    }

    func uuid(_ value: UInt8) -> UUID {
        UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, value))
    }

    func makeDraft(
        supportingEvidenceLogIDs: [UUID] = [],
        counterEvidenceLogIDs: [UUID] = []
    ) -> GeneratedCompass {
        GeneratedCompass(
            id: uuid(10),
            requestId: uuid(11),
            patternKind: .outdoorTimeAndStress,
            hypothesis: "Outdoor time may be associated with lower stress.",
            confidence: .medium,
            caveat: "This is an association, not proof of cause.",
            alternativeExplanation: "Workload may explain some of the change.",
            supportingEvidenceLogIDs: supportingEvidenceLogIDs,
            counterEvidenceLogIDs: counterEvidenceLogIDs,
            experimentTitle: "Try an outdoor reset",
            ifCue: "If lunch ends",
            thenAction: "Then step outside for ten minutes",
            fallback: "Stand by an open window for two minutes",
            followUpQuestion: "Did the outdoor reset fit your day?",
            durationDays: 7,
            plannedOpportunityCount: 5,
            outcomeLogType: .stress,
            source: .live,
            reflectionIncluded: true,
            generatedAt: utcDate(day: 16, hour: 10)
        )
    }

    func makePlan(
        title: String = "Try an outdoor reset",
        ifCue: String = "If lunch ends",
        thenAction: String = "Then step outside for ten minutes",
        fallback: String = "Stand by an open window for two minutes",
        scheduledTimeMinutes: Int = 12 * 60 + 30,
        weekdayMask: Int = 0b0111110,
        notificationOptIn: Bool = false,
        durationDays: Int = 7,
        plannedOpportunityCount: Int = 5
    ) -> ApprovedCompassPlan {
        ApprovedCompassPlan(
            title: title,
            ifCue: ifCue,
            thenAction: thenAction,
            fallback: fallback,
            scheduledTimeMinutes: scheduledTimeMinutes,
            weekdayMask: weekdayMask,
            notificationOptIn: notificationOptIn,
            durationDays: durationDays,
            plannedOpportunityCount: plannedOpportunityCount
        )
    }

    func makeHabit(
        id: UUID = UUID(),
        notificationsEnabled: Bool = true
    ) -> Habit {
        Habit(
            id: id,
            title: "Try an outdoor reset",
            category: .mind,
            routineTag: "Compass",
            scheduledTimeMinutes: 12 * 60 + 30,
            weekdayMask: 0b0111110,
            notificationsEnabled: notificationsEnabled,
            createdAt: utcDate(day: 16),
            updatedAt: utcDate(day: 16)
        )
    }

    func makeExperiment(
        id: UUID = UUID(),
        habitId: UUID,
        experimentEnd: Date? = nil
    ) -> CompassExperiment {
        CompassExperiment(
            id: id,
            patternKind: .outdoorTimeAndStress,
            habitId: habitId,
            title: "Try an outdoor reset",
            ifCue: "If lunch ends",
            thenAction: "Then step outside for ten minutes",
            fallback: "Stand by an open window for two minutes",
            outcomeLogType: .stress,
            outcomeDirection: .lowerIsBetter,
            baselineStart: utcDate(day: 9),
            baselineEnd: utcDate(day: 16),
            experimentStart: utcDate(day: 16),
            experimentEnd: experimentEnd ?? utcDate(day: 23),
            plannedOpportunityCount: 5,
            minimumMeaningfulChange: 0.5,
            createdAt: utcDate(day: 16)
        )
    }

    func makeFollowUp(
        verdict: ExperimentVerdict = .promising,
        reason: ExperimentVerdictReason = .meaningfulImprovement
    ) -> ExperimentFollowUp {
        ExperimentFollowUp(
            verdict: verdict,
            reason: reason,
            completedOpportunities: 4,
            plannedOpportunities: 5,
            adherenceRate: 0.8,
            baselineOutcome: MetricSummary(sampleCount: 5, mean: 7.2),
            experimentOutcome: MetricSummary(sampleCount: 5, mean: 5.8),
            improvementDelta: verdict == .promising ? 1.4 : 0.2
        )
    }

    @MainActor
    func dependencies(
        now: Date,
        save: @escaping (ModelContext) throws -> Void = { try $0.save() },
        requestAuthorization: @escaping () async -> Bool = { false },
        scheduleHabit: @escaping (Habit) async throws -> Void = { _ in },
        scheduleFollowUp: @escaping (CompassExperiment, Calendar) async throws -> Void = { _, _ in },
        cancelHabit: @escaping (Habit) -> Void = { _ in },
        cancelFollowUp: @escaping (UUID) -> Void = { _ in }
    ) -> CompassExperimentCoordinator.Dependencies {
        CompassExperimentCoordinator.Dependencies(
            now: { now },
            save: save,
            requestAuthorization: requestAuthorization,
            scheduleHabit: scheduleHabit,
            scheduleFollowUp: scheduleFollowUp,
            cancelHabit: cancelHabit,
            cancelFollowUp: cancelFollowUp
        )
    }

    @MainActor
    func inMemoryContainer() throws -> ModelContainer {
        let schema = Schema([
            Goal.self,
            DailyLog.self,
            DailyAction.self,
            Reflection.self,
            Habit.self,
            HabitCompletion.self,
            GeneratedCompass.self,
            CompassExperiment.self,
            CompassLearning.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
