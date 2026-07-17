import XCTest
@testable import LifeCompass

final class CompassContextBuilderTests: XCTestCase {
    func testBuilderUsesRequestScopedAliasesAndExcludesLocalIdentifiersAndNotes() throws {
        let fixture = makeEligibleFixture()
        let requestID = UUID(uuidString: "AAAAAAAA-BBBB-4CCC-8DDD-EEEEEEEEEEEE")!

        let preparation = try CompassContextBuilder.prepare(
            candidate: fixture.candidate,
            logs: fixture.logs,
            reflection: nil,
            includeReflection: false,
            requestID: requestID,
            calendar: utcCalendar
        )

        XCTAssertEqual(preparation.request.schemaVersion, "1")
        XCTAssertEqual(preparation.request.requestId, requestID)
        XCTAssertEqual(preparation.request.mode, .live)
        XCTAssertEqual(preparation.request.metrics.map(\.id), ["m1"])
        XCTAssertEqual(preparation.request.candidates.map(\.id), ["c1"])
        XCTAssertEqual(
            preparation.request.candidates[0].supportingEvidenceIds,
            ["e1", "e2", "e3"]
        )
        XCTAssertEqual(
            preparation.request.candidates[0].counterEvidenceIds,
            ["e4", "e5", "e6", "e7"]
        )
        XCTAssertTrue(preparation.request.evidence.allSatisfy { $0.id.hasPrefix("e") })
        XCTAssertEqual(Set(preparation.aliasToLogID.keys), Set(preparation.request.evidence.map(\.id)))
        XCTAssertNil(preparation.request.reflection)
        XCTAssertFalse(preparation.request.consent.reflectionTextIncluded)

        let payload = String(
            data: try JSONEncoder().encode(preparation.request),
            encoding: .utf8
        )!
        for log in fixture.logs {
            XCTAssertFalse(payload.localizedCaseInsensitiveContains(log.id.uuidString))
        }
        XCTAssertFalse(payload.contains("PRIVATE_NOTE"))
    }

    func testBuilderExcludesReflectionByDefaultAndBoundsItWhenConsented() throws {
        let fixture = makeEligibleFixture()
        let reflection = Reflection(
            weekStartDate: date(day: 1),
            wentWell: String(repeating: "w", count: 700),
            blockers: "Meetings interrupted the afternoon.",
            nextFocus: "Take a short outdoor break."
        )

        let excluded = try CompassContextBuilder.prepare(
            candidate: fixture.candidate,
            logs: fixture.logs,
            reflection: reflection,
            includeReflection: false,
            calendar: utcCalendar
        )
        XCTAssertNil(excluded.request.reflection)
        XCTAssertFalse(excluded.reflectionIncluded)

        let included = try CompassContextBuilder.prepare(
            candidate: fixture.candidate,
            logs: fixture.logs,
            reflection: reflection,
            includeReflection: true,
            calendar: utcCalendar
        )
        XCTAssertEqual(included.request.reflection?.wentWell.utf16.count, 500)
        XCTAssertEqual(included.request.reflection?.blockers, reflection.blockers)
        XCTAssertTrue(included.request.consent.reflectionTextIncluded)
        XCTAssertTrue(included.reflectionIncluded)
    }

    func testBuilderRejectsSparseEvidence() {
        let window = DateInterval(start: date(day: 1), end: date(day: 4))
        let stress = log(id: 1, day: 1, type: .stress, value: 4)
        let outdoor = log(id: 2, day: 1, type: .outdoorTime, value: 1)
        let candidate = CompassLoopEngine.outdoorTimeStressCandidate(
            from: [stress, outdoor],
            window: window,
            calendar: utcCalendar
        )

        XCTAssertThrowsError(
            try CompassContextBuilder.prepare(
                candidate: candidate,
                logs: [stress, outdoor],
                reflection: nil,
                includeReflection: false,
                calendar: utcCalendar
            )
        ) { error in
            XCTAssertEqual(error as? CompassContextBuilderError, .ineligibleEvidence)
        }
    }
}

private extension CompassContextBuilderTests {
    var utcCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    func makeEligibleFixture() -> (candidate: PatternCandidate, logs: [DailyLog]) {
        var logs: [DailyLog] = []
        let outdoorStress = [3.5, 4.0, 4.5]
        let comparisonStress = [6.0, 6.5, 7.0, 7.5, 6.0]

        for (index, stressValue) in outdoorStress.enumerated() {
            let day = index + 1
            logs.append(log(id: day * 10, day: day, type: .outdoorTime, value: 15))
            logs.append(log(id: day * 10 + 1, day: day, type: .stress, value: stressValue))
        }
        for (index, stressValue) in comparisonStress.enumerated() {
            logs.append(log(id: 100 + index, day: index + 4, type: .stress, value: stressValue))
        }

        let window = DateInterval(start: date(day: 1), end: date(day: 10))
        return (
            CompassLoopEngine.outdoorTimeStressCandidate(
                from: logs,
                window: window,
                calendar: utcCalendar
            ),
            logs
        )
    }

    func log(id: Int, day: Int, type: LogType, value: Double) -> DailyLog {
        DailyLog(
            id: uuid(id),
            date: date(day: day, hour: type == .outdoorTime ? 9 : 18),
            category: .mind,
            logType: type,
            value: value,
            unit: type == .stress ? "score" : "min",
            note: "PRIVATE_NOTE",
            createdAt: date(day: day, hour: 20)
        )
    }

    func date(day: Int, hour: Int = 0) -> Date {
        DateComponents(
            calendar: utcCalendar,
            timeZone: utcCalendar.timeZone,
            year: 2026,
            month: 7,
            day: day,
            hour: hour
        ).date!
    }

    func uuid(_ value: Int) -> UUID {
        UUID(uuidString: String(format: "00000000-0000-4000-8000-%012d", value))!
    }
}
