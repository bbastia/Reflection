import SwiftData
import XCTest
@testable import LifeCompass

final class CompassCoordinatorTests: XCTestCase {
    @MainActor
    func testCoordinatorDoesNotCallGeneratorBeforeConsent() async throws {
        let generator = StubCompassGenerator(response: .compass(makeEnvelope()))
        let coordinator = CompassCoordinator(generator: generator)
        let container = try inMemoryContainer()

        let result = await coordinator.generate(
            preparation: makePreparation(),
            consentApproved: false,
            in: container.mainContext
        )

        XCTAssertNil(result)
        XCTAssertEqual(generator.callCount, 0)
        XCTAssertEqual(coordinator.state, .failure(.consentRequired))
        XCTAssertTrue(try container.mainContext.fetch(FetchDescriptor<GeneratedCompass>()).isEmpty)
    }

    @MainActor
    func testCoordinatorPersistsValidatedLiveDraft() async throws {
        let preparation = makePreparation()
        let generator = StubCompassGenerator(
            response: .compass(makeEnvelope(requestID: preparation.request.requestId))
        )
        let coordinator = CompassCoordinator(generator: generator)
        let container = try inMemoryContainer()

        let result = await coordinator.generate(
            preparation: preparation,
            consentApproved: true,
            in: container.mainContext
        )
        let saved = try XCTUnwrap(
            container.mainContext.fetch(FetchDescriptor<GeneratedCompass>()).first
        )

        XCTAssertEqual(result?.id, saved.id)
        XCTAssertEqual(generator.callCount, 1)
        XCTAssertEqual(coordinator.state, .generated)
        XCTAssertEqual(saved.source, .live)
        XCTAssertEqual(saved.requestId, preparation.request.requestId)
        XCTAssertEqual(saved.supportingEvidenceLogIDs, [preparation.aliasToLogID["e1"]!])
        XCTAssertEqual(saved.counterEvidenceLogIDs, [preparation.aliasToLogID["e2"]!])
        XCTAssertFalse(saved.reflectionIncluded)
    }

    @MainActor
    func testCoordinatorRejectsInvalidResponseWithoutPersisting() async throws {
        let preparation = makePreparation()
        let invalidEnvelope = makeEnvelope(
            requestID: preparation.request.requestId,
            supportingEvidenceIds: ["e99"]
        )
        let coordinator = CompassCoordinator(
            generator: StubCompassGenerator(response: .compass(invalidEnvelope))
        )
        let container = try inMemoryContainer()

        let result = await coordinator.generate(
            preparation: preparation,
            consentApproved: true,
            in: container.mainContext
        )

        XCTAssertNil(result)
        XCTAssertEqual(coordinator.state, .failure(.invalidResponse))
        XCTAssertTrue(try container.mainContext.fetch(FetchDescriptor<GeneratedCompass>()).isEmpty)
    }

    @MainActor
    func testCoordinatorPreservesPreparationAndCreatesLabeledFallbackAfterFailure() async throws {
        let preparation = makePreparation()
        let coordinator = CompassCoordinator(
            generator: StubCompassGenerator(error: CompassAPIClientError.offline)
        )
        let container = try inMemoryContainer()

        _ = await coordinator.generate(
            preparation: preparation,
            consentApproved: true,
            in: container.mainContext
        )
        XCTAssertEqual(coordinator.state, .failure(.offline))
        XCTAssertEqual(coordinator.lastPreparation, preparation)

        let fallback = coordinator.useLocalFallback(
            preparation: preparation,
            in: container.mainContext
        )

        XCTAssertEqual(fallback?.source, .localFallback)
        XCTAssertFalse(try XCTUnwrap(fallback).reflectionIncluded)
        XCTAssertEqual(coordinator.state, .generated)
        XCTAssertEqual(try container.mainContext.fetch(FetchDescriptor<GeneratedCompass>()).count, 1)
    }
}

private final class StubCompassGenerator: CompassGenerating {
    private let response: CompassResponse?
    private let error: Error?
    private(set) var callCount = 0

    init(response: CompassResponse) {
        self.response = response
        self.error = nil
    }

    init(error: Error) {
        self.response = nil
        self.error = error
    }

    func generate(request: CompassRequest) async throws -> CompassResponse {
        callCount += 1
        if let error { throw error }
        return try XCTUnwrap(response)
    }
}

private extension CompassCoordinatorTests {
    @MainActor
    func inMemoryContainer() throws -> ModelContainer {
        try ModelContainer(
            for: GeneratedCompass.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    func makePreparation() -> CompassPreparation {
        let supportingID = UUID(uuidString: "00000000-0000-4000-8000-000000000001")!
        let counterID = UUID(uuidString: "00000000-0000-4000-8000-000000000002")!
        let requestID = UUID(uuidString: "AAAAAAAA-BBBB-4CCC-8DDD-EEEEEEEEEEEE")!
        let request = CompassRequest(
            schemaVersion: "1",
            requestId: requestID,
            mode: .live,
            window: CompassWindow(start: "2026-07-01", end: "2026-07-10", observedDays: 8),
            consent: CompassConsent(reflectionTextIncluded: false),
            metrics: [
                CompassMetric(id: "m1", kind: .stressAverage, value: 4, unit: .scoreOneToTen, sampleCount: 3)
            ],
            evidence: [
                CompassEvidence(id: "e1", date: "2026-07-01", kind: .outdoorTimeWithStress, summary: "Outdoor time logged; same-day stress 4.0/10."),
                CompassEvidence(id: "e2", date: "2026-07-02", kind: .comparisonDay, summary: "No outdoor time logged; stress 7.0/10.")
            ],
            candidates: [
                CompassCandidate(
                    id: "c1",
                    kind: .outdoorTimeAndStress,
                    hypothesisSeed: "Outdoor time was associated with lower same-day stress.",
                    supportingEvidenceIds: ["e1"],
                    counterEvidenceIds: ["e2"],
                    metricIds: ["m1"],
                    coverage: CompassCoverage(observedDays: 8, eligibleDays: 9)
                )
            ],
            reflection: nil
        )
        return CompassPreparation(
            request: request,
            aliasToLogID: ["e1": supportingID, "e2": counterID],
            patternKind: .outdoorTimeAndStress,
            outcomeLogType: .stress,
            exposedOutcome: MetricSummary(sampleCount: 3, mean: 4),
            comparisonOutcome: MetricSummary(sampleCount: 5, mean: 7),
            reflectionIncluded: false
        )
    }

    func makeEnvelope(
        requestID: UUID = UUID(uuidString: "AAAAAAAA-BBBB-4CCC-8DDD-EEEEEEEEEEEE")!,
        supportingEvidenceIds: [String] = ["e1"]
    ) -> CompassResponseEnvelope {
        CompassResponseEnvelope(
            schemaVersion: "1",
            requestId: requestID,
            kind: "compass",
            compass: CompassProposal(
                selectedCandidateId: "c1",
                hypothesis: "Outdoor time may be associated with lower same-day stress.",
                confidence: .medium,
                caveat: "This is an association, not proof of cause.",
                alternativeExplanation: "Workload or sleep may explain part of the difference.",
                supportingEvidenceIds: supportingEvidenceIds,
                counterEvidenceIds: ["e2"],
                experiment: CompassExperimentProposal(
                    title: "Take a short outdoor reset",
                    ifCue: "After lunch",
                    thenAction: "Walk outside for ten minutes",
                    fallbackAction: "Step outside for two minutes",
                    durationDays: 7,
                    opportunityCount: 7,
                    successMetricId: "m1",
                    followUpQuestion: "Did outdoor time coincide with lower stress this week?"
                )
            ),
            meta: CompassResponseMeta(
                source: "live",
                generatedAt: "2026-07-17T10:00:00.000Z"
            )
        )
    }
}
