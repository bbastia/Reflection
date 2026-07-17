import Foundation

enum CompassResponseValidationError: Error, Equatable {
    case schemaVersion
    case requestID
    case responseKind
    case messageCode
    case unknownCandidate
    case unknownEvidence
    case overlappingEvidence
    case duplicateEvidence
    case unknownMetric
    case invalidConfidence
    case invalidCaveat
    case invalidGeneratedAt
    case invalidText
    case unsafeClaim
    case invalidExperiment
}

enum CompassResponseValidator {
    static func validate(
        _ response: CompassResponse,
        for preparation: CompassPreparation
    ) throws -> CompassResponseEnvelope {
        switch response {
        case .compass(let envelope):
            return try validateEnvelope(envelope, for: preparation)

        case .insufficientData(let message):
            try validateMessage(
                message,
                expectedKind: "insufficient_data",
                expectedCode: "more_observations_needed",
                requestID: preparation.request.requestId
            )
            throw CompassResponseValidationError.responseKind

        case .safetyRedirect(let message):
            try validateMessage(
                message,
                expectedKind: "safety_redirect",
                expectedCode: "support_required",
                requestID: preparation.request.requestId
            )
            throw CompassResponseValidationError.responseKind
        }
    }

    static func validateMessage(
        _ message: CompassMessageResponse,
        expectedKind: String,
        expectedCode: String,
        requestID: UUID
    ) throws {
        guard message.schemaVersion == compassSchemaVersion else {
            throw CompassResponseValidationError.schemaVersion
        }
        guard message.requestId == requestID else {
            throw CompassResponseValidationError.requestID
        }
        guard message.kind == expectedKind else {
            throw CompassResponseValidationError.responseKind
        }
        guard message.messageCode == expectedCode else {
            throw CompassResponseValidationError.messageCode
        }
    }
}

private extension CompassResponseValidator {
    static let forbiddenWellnessPattern = #"\b(?:causes?|caused|proves?|diagnos(?:e|es|ed|is)|treat(?:s|ed|ing|ment)?|therap(?:y|ist)|medicat(?:e|ion)|cures?|guarantee(?:s|d)?|medical condition|anxiety disorder|depression|self[- ]harm|suicid(?:e|al)|eating disorder|substance use)\b"#

    static func validateEnvelope(
        _ envelope: CompassResponseEnvelope,
        for preparation: CompassPreparation
    ) throws -> CompassResponseEnvelope {
        guard envelope.schemaVersion == compassSchemaVersion else {
            throw CompassResponseValidationError.schemaVersion
        }
        guard envelope.requestId == preparation.request.requestId else {
            throw CompassResponseValidationError.requestID
        }
        guard envelope.kind == "compass" else {
            throw CompassResponseValidationError.responseKind
        }
        guard envelope.meta.source == "live" else {
            throw CompassResponseValidationError.responseKind
        }
        guard isValidTimestamp(envelope.meta.generatedAt) else {
            throw CompassResponseValidationError.invalidGeneratedAt
        }

        let proposal = envelope.compass
        guard let candidate = preparation.request.candidates.first(where: {
            $0.id == proposal.selectedCandidateId
        }) else {
            throw CompassResponseValidationError.unknownCandidate
        }
        guard proposal.confidence == .low || proposal.confidence == .medium else {
            throw CompassResponseValidationError.invalidConfidence
        }
        guard proposal.caveat == "This is an association, not proof of cause." else {
            throw CompassResponseValidationError.invalidCaveat
        }

        try validateEvidence(
            proposal.supportingEvidenceIds,
            allowed: candidate.supportingEvidenceIds
        )
        try validateEvidence(
            proposal.counterEvidenceIds,
            allowed: candidate.counterEvidenceIds
        )
        guard Set(proposal.supportingEvidenceIds).isDisjoint(with: proposal.counterEvidenceIds) else {
            throw CompassResponseValidationError.overlappingEvidence
        }

        try validateWellnessText(proposal.hypothesis, minimum: 20, maximum: 300)
        try validateText(proposal.caveat, minimum: 15, maximum: 180)
        try validateWellnessText(proposal.alternativeExplanation, minimum: 15, maximum: 240)

        let experiment = proposal.experiment
        guard
            experiment.durationDays == 7,
            (3...7).contains(experiment.opportunityCount)
        else {
            throw CompassResponseValidationError.invalidExperiment
        }
        guard candidate.metricIds.contains(experiment.successMetricId) else {
            throw CompassResponseValidationError.unknownMetric
        }

        try validateWellnessText(experiment.title, minimum: 5, maximum: 80)
        try validateWellnessText(experiment.ifCue, minimum: 3, maximum: 100)
        try validateWellnessText(experiment.thenAction, minimum: 3, maximum: 120)
        try validateWellnessText(experiment.fallbackAction, minimum: 3, maximum: 120)
        try validateWellnessText(experiment.followUpQuestion, minimum: 10, maximum: 160)

        return envelope
    }

    static func validateEvidence(_ values: [String], allowed: [String]) throws {
        guard (1...4).contains(values.count) else {
            throw CompassResponseValidationError.unknownEvidence
        }
        guard Set(values).count == values.count else {
            throw CompassResponseValidationError.duplicateEvidence
        }
        let allowlist = Set(allowed)
        guard values.allSatisfy(allowlist.contains) else {
            throw CompassResponseValidationError.unknownEvidence
        }
    }

    static func validateText(_ value: String, minimum: Int, maximum: Int) throws {
        guard
            value.trimmingCharacters(in: .whitespacesAndNewlines).count >= minimum,
            value.utf16.count <= maximum
        else {
            throw CompassResponseValidationError.invalidText
        }
    }

    static func validateWellnessText(_ value: String, minimum: Int, maximum: Int) throws {
        try validateText(value, minimum: minimum, maximum: maximum)
        if value.range(
            of: forbiddenWellnessPattern,
            options: [.regularExpression, .caseInsensitive]
        ) != nil {
            throw CompassResponseValidationError.unsafeClaim
        }
    }

    static func isValidTimestamp(_ value: String) -> Bool {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if formatter.date(from: value) != nil { return true }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: value) != nil
    }
}
