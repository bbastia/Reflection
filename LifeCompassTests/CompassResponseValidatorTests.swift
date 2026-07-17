import XCTest
@testable import LifeCompass

final class CompassResponseValidatorTests: XCTestCase {
    func testValidatorAcceptsAllowlistedCompass() throws {
        let preparation = makePreparation()
        let envelope = makeEnvelope(requestID: preparation.request.requestId)

        XCTAssertEqual(
            try CompassResponseValidator.validate(.compass(envelope), for: preparation),
            envelope
        )
    }

    func testValidatorRejectsUnknownEvidenceAndMetricIDs() {
        let preparation = makePreparation()
        let unknownEvidence = makeEnvelope(
            requestID: preparation.request.requestId,
            supportingEvidenceIds: ["e99"]
        )
        XCTAssertThrowsError(
            try CompassResponseValidator.validate(.compass(unknownEvidence), for: preparation)
        ) { error in
            XCTAssertEqual(error as? CompassResponseValidationError, .unknownEvidence)
        }

        let unknownMetric = makeEnvelope(
            requestID: preparation.request.requestId,
            successMetricId: "m99"
        )
        XCTAssertThrowsError(
            try CompassResponseValidator.validate(.compass(unknownMetric), for: preparation)
        ) { error in
            XCTAssertEqual(error as? CompassResponseValidationError, .unknownMetric)
        }
    }

    func testValidatorRejectsWrongRequestDuplicateEvidenceAndUnsafeClaims() {
        let preparation = makePreparation()
        let wrongRequest = makeEnvelope(requestID: UUID())
        XCTAssertThrowsError(
            try CompassResponseValidator.validate(.compass(wrongRequest), for: preparation)
        ) { error in
            XCTAssertEqual(error as? CompassResponseValidationError, .requestID)
        }

        let duplicateEvidence = makeEnvelope(
            requestID: preparation.request.requestId,
            supportingEvidenceIds: ["e1", "e1"]
        )
        XCTAssertThrowsError(
            try CompassResponseValidator.validate(.compass(duplicateEvidence), for: preparation)
        ) { error in
            XCTAssertEqual(error as? CompassResponseValidationError, .duplicateEvidence)
        }

        let unsafe = makeEnvelope(
            requestID: preparation.request.requestId,
            hypothesis: "Outdoor time causes anxiety disorder symptoms to disappear."
        )
        XCTAssertThrowsError(
            try CompassResponseValidator.validate(.compass(unsafe), for: preparation)
        ) { error in
            XCTAssertEqual(error as? CompassResponseValidationError, .unsafeClaim)
        }
    }

    func testValidatorChecksMessageResponseCodes() throws {
        let preparation = makePreparation()
        let message = CompassMessageResponse(
            schemaVersion: "1",
            requestId: preparation.request.requestId,
            kind: "insufficient_data",
            messageCode: "more_observations_needed"
        )

        XCTAssertNoThrow(
            try CompassResponseValidator.validateMessage(
                message,
                expectedKind: "insufficient_data",
                expectedCode: "more_observations_needed",
                requestID: preparation.request.requestId
            )
        )
    }
}

private extension CompassResponseValidatorTests {
    func makePreparation() -> CompassPreparation {
        let requestID = UUID(uuidString: "AAAAAAAA-BBBB-4CCC-8DDD-EEEEEEEEEEEE")!
        let request = CompassRequest(
            schemaVersion: "1",
            requestId: requestID,
            mode: .live,
            window: CompassWindow(start: "2026-07-01", end: "2026-07-10", observedDays: 8),
            consent: CompassConsent(reflectionTextIncluded: false),
            metrics: [
                CompassMetric(
                    id: "m1",
                    kind: .stressAverage,
                    value: 4,
                    unit: .scoreOneToTen,
                    sampleCount: 3
                )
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
            aliasToLogID: ["e1": UUID(), "e2": UUID()],
            patternKind: .outdoorTimeAndStress,
            outcomeLogType: .stress,
            exposedOutcome: MetricSummary(sampleCount: 3, mean: 4),
            comparisonOutcome: MetricSummary(sampleCount: 5, mean: 7),
            reflectionIncluded: false
        )
    }

    func makeEnvelope(
        requestID: UUID,
        supportingEvidenceIds: [String] = ["e1"],
        successMetricId: String = "m1",
        hypothesis: String = "Outdoor time may be associated with lower same-day stress."
    ) -> CompassResponseEnvelope {
        CompassResponseEnvelope(
            schemaVersion: "1",
            requestId: requestID,
            kind: "compass",
            compass: CompassProposal(
                selectedCandidateId: "c1",
                hypothesis: hypothesis,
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
                    successMetricId: successMetricId,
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
