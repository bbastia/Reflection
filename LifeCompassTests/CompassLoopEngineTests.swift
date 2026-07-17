import XCTest
@testable import LifeCompass

final class CompassLoopEngineTests: XCTestCase {
    private let actionHabitID = UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0))

    func testCandidateUsesLatestValidStressLogPerDayAndHalfOpenWindow() throws {
        let window = interval(startDay: 1, endDay: 4)
        let beforeWindow = log(
            id: 1,
            type: .stress,
            value: 1,
            at: utcDate(month: 4, day: 30, hour: 23, minute: 59)
        )
        let earlierObservation = log(
            id: 2,
            type: .stress,
            value: 8,
            at: utcDate(day: 1, hour: 9),
            createdAt: utcDate(day: 1, hour: 15)
        )
        let laterObservation = log(
            id: 3,
            type: .stress,
            value: 7,
            at: utcDate(day: 1, hour: 10),
            createdAt: utcDate(day: 1, hour: 8)
        )
        let laterCreated = log(
            id: 4,
            type: .stress,
            value: 6,
            at: utcDate(day: 1, hour: 10),
            createdAt: utcDate(day: 1, hour: 9)
        )
        let UUIDTieBreakerWinner = log(
            id: 5,
            type: .stress,
            value: 4,
            at: utcDate(day: 1, hour: 10),
            createdAt: utcDate(day: 1, hour: 9)
        )
        let invalidLaterStress = log(
            id: 6,
            type: .stress,
            value: 11,
            at: utcDate(day: 1, hour: 11)
        )
        let outdoor = log(
            id: 7,
            type: .outdoorTime,
            value: 1,
            at: utcDate(day: 1, hour: 8)
        )
        let comparisonStress = log(
            id: 8,
            type: .stress,
            value: 7,
            at: utcDate(day: 2, hour: 12)
        )
        let nonFiniteStress = log(
            id: 9,
            type: .stress,
            value: .nan,
            at: utcDate(day: 3, hour: 12)
        )
        let endBoundaryStress = log(
            id: 10,
            type: .stress,
            value: 1,
            at: window.end
        )
        let endBoundaryOutdoor = log(
            id: 11,
            type: .outdoorTime,
            value: 1,
            at: window.end
        )

        let candidate = CompassLoopEngine.outdoorTimeStressCandidate(
            from: [
                endBoundaryOutdoor,
                laterCreated,
                nonFiniteStress,
                earlierObservation,
                endBoundaryStress,
                comparisonStress,
                invalidLaterStress,
                laterObservation,
                outdoor,
                beforeWindow,
                UUIDTieBreakerWinner
            ],
            window: window,
            calendar: utcCalendar
        )

        XCTAssertEqual(candidate.window, window)
        XCTAssertEqual(candidate.exposedOutcome, MetricSummary(sampleCount: 1, mean: 4))
        XCTAssertEqual(candidate.comparisonOutcome, MetricSummary(sampleCount: 1, mean: 7))
        XCTAssertEqual(candidate.supportingEvidenceLogIDs, [outdoor.id, UUIDTieBreakerWinner.id])
        XCTAssertEqual(candidate.counterEvidenceLogIDs, [comparisonStress.id])
        XCTAssertEqual(try XCTUnwrap(candidate.improvementDelta), 3, accuracy: 0.001)
    }

    func testCandidateGroupsStressByOutdoorTimeAndCapturesUsedEvidenceIDs() throws {
        let firstStress = log(id: 20, type: .stress, value: 4, at: utcDate(day: 1, hour: 12))
        let firstOldOutdoor = log(id: 21, type: .outdoorTime, value: 1, at: utcDate(day: 1, hour: 8))
        let firstChosenOutdoor = log(id: 22, type: .outdoorTime, value: 2, at: utcDate(day: 1, hour: 12))
        let secondStress = log(id: 23, type: .stress, value: 8, at: utcDate(day: 2, hour: 12))
        let zeroOutdoor = log(id: 24, type: .outdoorTime, value: 0, at: utcDate(day: 2, hour: 12))
        let thirdStress = log(id: 25, type: .stress, value: 7, at: utcDate(day: 3, hour: 12))
        let fourthStress = log(id: 26, type: .stress, value: 6, at: utcDate(day: 4, hour: 12))
        let fourthOutdoor = log(id: 27, type: .outdoorTime, value: 1, at: utcDate(day: 4, hour: 12))
        let nonFiniteOutdoor = log(
            id: 28,
            type: .outdoorTime,
            value: .infinity,
            at: utcDate(day: 3, hour: 12)
        )

        let candidate = CompassLoopEngine.outdoorTimeStressCandidate(
            from: [
                fourthStress,
                firstOldOutdoor,
                secondStress,
                firstStress,
                zeroOutdoor,
                fourthOutdoor,
                thirdStress,
                nonFiniteOutdoor,
                firstChosenOutdoor
            ],
            window: interval(startDay: 1, endDay: 5),
            calendar: utcCalendar
        )

        XCTAssertEqual(candidate.patternKind, .outdoorTimeAndStress)
        XCTAssertEqual(candidate.exposureLogType, .outdoorTime)
        XCTAssertEqual(candidate.outcomeLogType, .stress)
        XCTAssertEqual(candidate.outcomeDirection, .lowerIsBetter)
        XCTAssertEqual(candidate.exposedOutcome, MetricSummary(sampleCount: 2, mean: 5))
        XCTAssertEqual(candidate.comparisonOutcome, MetricSummary(sampleCount: 2, mean: 7.5))
        XCTAssertEqual(
            candidate.supportingEvidenceLogIDs,
            [firstChosenOutdoor.id, firstStress.id, fourthOutdoor.id, fourthStress.id]
        )
        XCTAssertEqual(candidate.counterEvidenceLogIDs, [secondStress.id, thirdStress.id])
        XCTAssertFalse(candidate.supportingEvidenceLogIDs.contains(firstOldOutdoor.id))
        XCTAssertFalse(candidate.supportingEvidenceLogIDs.contains(zeroOutdoor.id))
        XCTAssertFalse(candidate.supportingEvidenceLogIDs.contains(nonFiniteOutdoor.id))
        XCTAssertEqual(try XCTUnwrap(candidate.improvementDelta), 2.5, accuracy: 0.001)
    }

    func testCandidateIncludesCounterEvidenceFromComparisonDays() {
        let exposedStress = log(id: 30, type: .stress, value: 6, at: utcDate(day: 1, hour: 12))
        let outdoor = log(id: 31, type: .outdoorTime, value: 1, at: utcDate(day: 1, hour: 12))
        let contradictingComparison = log(id: 32, type: .stress, value: 4, at: utcDate(day: 2, hour: 12))
        let otherComparison = log(id: 33, type: .stress, value: 8, at: utcDate(day: 3, hour: 12))
        let negativeOutdoor = log(id: 34, type: .outdoorTime, value: -1, at: utcDate(day: 3, hour: 12))

        let candidate = CompassLoopEngine.outdoorTimeStressCandidate(
            from: [negativeOutdoor, otherComparison, outdoor, contradictingComparison, exposedStress],
            window: interval(startDay: 1, endDay: 4),
            calendar: utcCalendar
        )

        XCTAssertEqual(candidate.supportingEvidenceLogIDs, [outdoor.id, exposedStress.id])
        XCTAssertEqual(
            candidate.counterEvidenceLogIDs,
            [contradictingComparison.id, otherComparison.id]
        )
    }

    func testEvidenceRequiresEightTotalDaysAndThreePerGroup() {
        let tooFewTotalAndExposed = candidate(
            exposedCount: 2,
            exposedMean: 4,
            comparisonCount: 5,
            comparisonMean: 5,
            improvementDelta: 1
        )
        let enoughTotalButTooFewExposed = candidate(
            exposedCount: 2,
            exposedMean: 4,
            comparisonCount: 6,
            comparisonMean: 5,
            improvementDelta: 1
        )
        let tooFewTotalAndComparison = candidate(
            exposedCount: 5,
            exposedMean: 4,
            comparisonCount: 2,
            comparisonMean: 5,
            improvementDelta: 1
        )
        let eligible = candidate(
            exposedCount: 3,
            exposedMean: 4,
            comparisonCount: 5,
            comparisonMean: 5,
            improvementDelta: 1
        )

        XCTAssertEqual(
            CompassLoopEngine.validateEvidence(for: tooFewTotalAndExposed).issues,
            [.insufficientTotalOutcomeDays, .insufficientExposedOutcomeDays]
        )
        XCTAssertEqual(
            CompassLoopEngine.validateEvidence(for: enoughTotalButTooFewExposed).issues,
            [.insufficientExposedOutcomeDays]
        )
        XCTAssertEqual(
            CompassLoopEngine.validateEvidence(for: tooFewTotalAndComparison).issues,
            [.insufficientTotalOutcomeDays, .insufficientComparisonOutcomeDays]
        )
        XCTAssertTrue(CompassLoopEngine.validateEvidence(for: eligible).isEligible)

        let invalidWindow = candidate(
            exposedCount: 0,
            exposedMean: nil,
            comparisonCount: 0,
            comparisonMean: nil,
            improvementDelta: nil,
            windowDuration: 0
        )
        XCTAssertEqual(
            CompassLoopEngine.validateEvidence(for: invalidWindow).issues,
            [
                .invalidWindow,
                .insufficientTotalOutcomeDays,
                .insufficientExposedOutcomeDays,
                .insufficientComparisonOutcomeDays,
                .improvementBelowThreshold
            ]
        )
    }

    func testEvidenceRequiresHalfPointImprovementInExpectedDirection() throws {
        let lowerIsBetterAtThreshold = candidate(
            exposedCount: 3,
            exposedMean: 4.5,
            comparisonCount: 5,
            comparisonMean: 5,
            improvementDelta: 0.5
        )
        let lowerIsBetterBelowThreshold = candidate(
            exposedCount: 3,
            exposedMean: 4.51,
            comparisonCount: 5,
            comparisonMean: 5,
            improvementDelta: 0.49
        )
        let higherIsBetterAtThreshold = candidate(
            exposedCount: 3,
            exposedMean: 5,
            comparisonCount: 5,
            comparisonMean: 4.5,
            direction: .higherIsBetter,
            improvementDelta: 0.5
        )
        let oppositeDirection = candidate(
            exposedCount: 3,
            exposedMean: 5.5,
            comparisonCount: 5,
            comparisonMean: 5,
            improvementDelta: -0.5
        )

        XCTAssertTrue(CompassLoopEngine.validateEvidence(for: lowerIsBetterAtThreshold).isEligible)
        XCTAssertEqual(
            CompassLoopEngine.validateEvidence(for: lowerIsBetterBelowThreshold).issues,
            [.improvementBelowThreshold]
        )
        XCTAssertTrue(CompassLoopEngine.validateEvidence(for: higherIsBetterAtThreshold).isEligible)
        XCTAssertEqual(
            CompassLoopEngine.validateEvidence(for: oppositeDirection).issues,
            [.improvementBelowThreshold]
        )
        XCTAssertEqual(
            try XCTUnwrap(CompassLoopEngine.outdoorTimeStressCandidate(
                from: [
                    log(id: 40, type: .stress, value: 4.5, at: utcDate(day: 1)),
                    log(id: 41, type: .outdoorTime, value: 1, at: utcDate(day: 1)),
                    log(id: 42, type: .stress, value: 5, at: utcDate(day: 2))
                ],
                window: interval(startDay: 1, endDay: 3),
                calendar: utcCalendar
            ).improvementDelta),
            0.5,
            accuracy: 0.001
        )
    }

    func testFollowUpIsInconclusiveBeforeExperimentEnd() {
        let result = CompassLoopEngine.followUp(
            for: experiment(),
            logs: successfulOutcomeLogs(),
            completions: completedDays([4, 5, 6]),
            asOf: utcDate(day: 8, hour: 23),
            calendar: utcCalendar
        )

        XCTAssertEqual(result.verdict, .inconclusive)
        XCTAssertEqual(result.reason, .experimentInProgress)
        XCTAssertEqual(result.completedOpportunities, 3)
        XCTAssertEqual(result.plannedOpportunities, 5)
        XCTAssertEqual(result.adherenceRate, 0.6, accuracy: 0.001)
    }

    func testFollowUpIsInconclusiveBelowThreeOfFiveCompletions() {
        let belowMinimumCount = CompassLoopEngine.followUp(
            for: experiment(),
            logs: successfulOutcomeLogs(),
            completions: completedDays([4, 5]),
            asOf: utcDate(day: 9),
            calendar: utcCalendar
        )
        let belowMinimumRate = CompassLoopEngine.followUp(
            for: experiment(plannedOpportunityCount: 6),
            logs: successfulOutcomeLogs(),
            completions: completedDays([4, 5, 6]),
            asOf: utcDate(day: 9),
            calendar: utcCalendar
        )

        XCTAssertEqual(belowMinimumCount.verdict, .inconclusive)
        XCTAssertEqual(belowMinimumCount.reason, .insufficientAdherence)
        XCTAssertEqual(belowMinimumCount.completedOpportunities, 2)
        XCTAssertEqual(belowMinimumCount.adherenceRate, 0.4, accuracy: 0.001)
        XCTAssertEqual(belowMinimumRate.reason, .insufficientAdherence)
        XCTAssertEqual(belowMinimumRate.completedOpportunities, 3)
        XCTAssertEqual(belowMinimumRate.adherenceRate, 0.5, accuracy: 0.001)
    }

    func testFollowUpIsInconclusiveWithInsufficientPeriodOutcomes() {
        let insufficientBaseline = CompassLoopEngine.followUp(
            for: experiment(),
            logs: [
                outcomeLog(id: 50, day: 1, value: 7),
                outcomeLog(id: 51, day: 2, value: 7),
                outcomeLog(id: 52, day: 4, value: 6.5),
                outcomeLog(id: 53, day: 5, value: 6.5),
                outcomeLog(id: 54, day: 6, value: 6.5)
            ],
            completions: completedDays([4, 5, 6]),
            asOf: utcDate(day: 9),
            calendar: utcCalendar
        )
        let insufficientExperiment = CompassLoopEngine.followUp(
            for: experiment(),
            logs: [
                outcomeLog(id: 55, day: 1, value: 7),
                outcomeLog(id: 56, day: 2, value: 7),
                outcomeLog(id: 57, day: 3, value: 7),
                outcomeLog(id: 58, day: 4, value: 6.5),
                outcomeLog(id: 59, day: 5, value: 6.5)
            ],
            completions: completedDays([4, 5, 6]),
            asOf: utcDate(day: 9),
            calendar: utcCalendar
        )

        XCTAssertEqual(insufficientBaseline.verdict, .inconclusive)
        XCTAssertEqual(insufficientBaseline.reason, .insufficientBaselineOutcomes)
        XCTAssertEqual(insufficientBaseline.baselineOutcome.sampleCount, 2)
        XCTAssertEqual(insufficientExperiment.verdict, .inconclusive)
        XCTAssertEqual(insufficientExperiment.reason, .insufficientExperimentOutcomes)
        XCTAssertEqual(insufficientExperiment.experimentOutcome.sampleCount, 2)
    }

    func testFollowUpIsPromisingForHalfPointLowerStress() throws {
        let result = CompassLoopEngine.followUp(
            for: experiment(),
            logs: successfulOutcomeLogs(),
            completions: completedDays([4, 5, 6]),
            asOf: utcDate(day: 9),
            calendar: utcCalendar
        )

        XCTAssertEqual(result.verdict, .promising)
        XCTAssertEqual(result.reason, .meaningfulImprovement)
        XCTAssertEqual(result.completedOpportunities, 3)
        XCTAssertEqual(result.plannedOpportunities, 5)
        XCTAssertEqual(result.adherenceRate, 0.6, accuracy: 0.001)
        XCTAssertEqual(result.baselineOutcome.sampleCount, 3)
        XCTAssertEqual(try XCTUnwrap(result.baselineOutcome.mean), 7, accuracy: 0.001)
        XCTAssertEqual(result.experimentOutcome.sampleCount, 3)
        XCTAssertEqual(try XCTUnwrap(result.experimentOutcome.mean), 6.5, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(result.improvementDelta), 0.5, accuracy: 0.001)
    }

    func testFollowUpIsNotSupportedForSmallerOrOppositeChange() {
        let smallerChange = CompassLoopEngine.followUp(
            for: experiment(),
            logs: outcomeLogs(baselineValue: 7, experimentValue: 6.6, firstID: 70),
            completions: completedDays([4, 5, 6]),
            asOf: utcDate(day: 9),
            calendar: utcCalendar
        )
        let oppositeChange = CompassLoopEngine.followUp(
            for: experiment(),
            logs: outcomeLogs(baselineValue: 7, experimentValue: 7.5, firstID: 80),
            completions: completedDays([4, 5, 6]),
            asOf: utcDate(day: 9),
            calendar: utcCalendar
        )

        XCTAssertEqual(smallerChange.verdict, .notSupported)
        XCTAssertEqual(smallerChange.reason, .belowMeaningfulChange)
        XCTAssertEqual(smallerChange.improvementDelta ?? 0, 0.4, accuracy: 0.001)
        XCTAssertEqual(oppositeChange.verdict, .notSupported)
        XCTAssertEqual(oppositeChange.reason, .oppositeDirection)
        XCTAssertEqual(oppositeChange.improvementDelta ?? 0, -0.5, accuracy: 0.001)
    }

    func testFollowUpIgnoresWrongHabitWrongLogTypeAndDuplicateDays() throws {
        let wrongHabitID = UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0))
        let logs = [
            outcomeLog(id: 90, day: 1, hour: 8, value: 9),
            outcomeLog(id: 91, day: 1, hour: 9, value: 7),
            log(id: 92, type: .mood, value: 1, at: utcDate(day: 1, hour: 10)),
            outcomeLog(id: 93, day: 2, value: 7),
            outcomeLog(id: 94, day: 3, value: 7),
            outcomeLog(id: 95, day: 4, hour: 8, value: 9),
            outcomeLog(id: 96, day: 4, hour: 9, value: 6),
            outcomeLog(id: 97, day: 5, value: 6),
            outcomeLog(id: 98, day: 6, value: 6),
            outcomeLog(id: 99, day: 9, value: 1)
        ]
        let completions = [
            completion(id: 100, habitID: actionHabitID, day: 4),
            completion(id: 101, habitID: actionHabitID, day: 4),
            completion(id: 102, habitID: actionHabitID, day: 5),
            completion(id: 103, habitID: wrongHabitID, day: 6),
            completion(id: 104, habitID: actionHabitID, day: 7, isCompleted: false),
            completion(id: 105, habitID: actionHabitID, day: 9)
        ]

        let result = CompassLoopEngine.followUp(
            for: experiment(),
            logs: logs,
            completions: completions,
            asOf: utcDate(day: 10),
            calendar: utcCalendar
        )

        XCTAssertEqual(result.reason, .insufficientAdherence)
        XCTAssertEqual(result.completedOpportunities, 2)
        XCTAssertEqual(result.baselineOutcome.sampleCount, 3)
        XCTAssertEqual(try XCTUnwrap(result.baselineOutcome.mean), 7, accuracy: 0.001)
        XCTAssertEqual(result.experimentOutcome.sampleCount, 3)
        XCTAssertEqual(try XCTUnwrap(result.experimentOutcome.mean), 6, accuracy: 0.001)
    }

    func testFollowUpCancellationAndInvalidConfigurationPrecedeOtherRules() {
        let cancelled = CompassLoopEngine.followUp(
            for: experiment(
                plannedOpportunityCount: 0,
                minimumMeaningfulChange: 0,
                wasCancelled: true
            ),
            logs: [],
            completions: [],
            asOf: utcDate(day: 1),
            calendar: utcCalendar
        )

        XCTAssertEqual(cancelled.verdict, .inconclusive)
        XCTAssertEqual(cancelled.reason, .cancelled)

        let invalidInputs = [
            experiment(baselineEndDay: 1),
            experiment(baselineEndDay: 5, experimentStartDay: 4),
            experiment(plannedOpportunityCount: 0),
            experiment(minimumMeaningfulChange: 0),
            experiment(minimumMeaningfulChange: .nan)
        ]

        for invalidInput in invalidInputs {
            let result = CompassLoopEngine.followUp(
                for: invalidInput,
                logs: [],
                completions: [],
                asOf: utcDate(day: 1),
                calendar: utcCalendar
            )

            XCTAssertEqual(result.verdict, .inconclusive)
            XCTAssertEqual(result.reason, .invalidConfiguration)
        }
    }
}

private extension CompassLoopEngineTests {
    var utcCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US_POSIX")
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        calendar.firstWeekday = 2
        calendar.minimumDaysInFirstWeek = 4
        return calendar
    }

    func utcDate(
        month: Int = 5,
        day: Int,
        hour: Int = 0,
        minute: Int = 0
    ) -> Date {
        var components = DateComponents()
        components.calendar = utcCalendar
        components.timeZone = utcCalendar.timeZone
        components.year = 2026
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute
        return utcCalendar.date(from: components)!
    }

    func interval(startDay: Int, endDay: Int) -> DateInterval {
        DateInterval(start: utcDate(day: startDay), end: utcDate(day: endDay))
    }

    func uuid(_ id: UInt8) -> UUID {
        UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, id))
    }

    func log(
        id: UInt8,
        type: LogType,
        value: Double,
        at date: Date,
        createdAt: Date? = nil
    ) -> DailyLog {
        DailyLog(
            id: uuid(id),
            date: date,
            category: .mind,
            logType: type,
            value: value,
            unit: type.defaultUnit,
            createdAt: createdAt ?? date
        )
    }

    func outcomeLog(
        id: UInt8,
        day: Int,
        hour: Int = 12,
        value: Double
    ) -> DailyLog {
        log(id: id, type: .stress, value: value, at: utcDate(day: day, hour: hour))
    }

    func completion(
        id: UInt8,
        habitID: UUID,
        day: Int,
        isCompleted: Bool = true
    ) -> HabitCompletion {
        let date = utcDate(day: day)
        let completion = HabitCompletion(
            id: uuid(id),
            habitId: habitID,
            date: date,
            completedAt: isCompleted ? utcDate(day: day, hour: 12) : nil,
            isCompleted: isCompleted
        )
        completion.date = utcCalendar.startOfDay(for: date)
        return completion
    }

    func candidate(
        exposedCount: Int,
        exposedMean: Double?,
        comparisonCount: Int,
        comparisonMean: Double?,
        direction: OutcomeDirection = .lowerIsBetter,
        improvementDelta: Double?,
        windowDuration: TimeInterval = 7 * 24 * 60 * 60
    ) -> PatternCandidate {
        let start = utcDate(day: 1)
        return PatternCandidate(
            patternKind: .outdoorTimeAndStress,
            exposureLogType: .outdoorTime,
            outcomeLogType: .stress,
            outcomeDirection: direction,
            window: DateInterval(start: start, duration: windowDuration),
            exposedOutcome: MetricSummary(sampleCount: exposedCount, mean: exposedMean),
            comparisonOutcome: MetricSummary(sampleCount: comparisonCount, mean: comparisonMean),
            supportingEvidenceLogIDs: [],
            counterEvidenceLogIDs: [],
            improvementDelta: improvementDelta
        )
    }

    func experiment(
        baselineStartDay: Int = 1,
        baselineEndDay: Int = 4,
        experimentStartDay: Int = 4,
        experimentEndDay: Int = 9,
        plannedOpportunityCount: Int = 5,
        minimumMeaningfulChange: Double = 0.5,
        wasCancelled: Bool = false
    ) -> ExperimentEvaluationInput {
        ExperimentEvaluationInput(
            actionHabitId: actionHabitID,
            outcomeLogType: .stress,
            outcomeDirection: .lowerIsBetter,
            baselineWindow: interval(startDay: baselineStartDay, endDay: baselineEndDay),
            experimentWindow: interval(startDay: experimentStartDay, endDay: experimentEndDay),
            plannedOpportunityCount: plannedOpportunityCount,
            minimumMeaningfulChange: minimumMeaningfulChange,
            wasCancelled: wasCancelled
        )
    }

    func successfulOutcomeLogs() -> [DailyLog] {
        outcomeLogs(baselineValue: 7, experimentValue: 6.5, firstID: 110)
    }

    func outcomeLogs(
        baselineValue: Double,
        experimentValue: Double,
        firstID: UInt8
    ) -> [DailyLog] {
        [
            outcomeLog(id: firstID, day: 1, value: baselineValue),
            outcomeLog(id: firstID + 1, day: 2, value: baselineValue),
            outcomeLog(id: firstID + 2, day: 3, value: baselineValue),
            outcomeLog(id: firstID + 3, day: 4, value: experimentValue),
            outcomeLog(id: firstID + 4, day: 5, value: experimentValue),
            outcomeLog(id: firstID + 5, day: 6, value: experimentValue)
        ]
    }

    func completedDays(_ days: [Int]) -> [HabitCompletion] {
        days.enumerated().map { offset, day in
            completion(
                id: UInt8(120 + offset),
                habitID: actionHabitID,
                day: day
            )
        }
    }
}
