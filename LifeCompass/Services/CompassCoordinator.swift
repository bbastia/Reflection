import Combine
import Foundation
import SwiftData

enum CompassGenerationState: Equatable {
    case idle
    case generating
    case generated
    case insufficientData
    case safetyRedirect
    case failure(CompassGenerationFailure)
}

enum CompassGenerationFailure: Error, Equatable {
    case consentRequired
    case backendNotConfigured
    case invalidRequest
    case requestTooLarge
    case rateLimited
    case timedOut
    case offline
    case serviceUnavailable
    case invalidResponse
    case persistence

    var title: String {
        switch self {
        case .consentRequired: "Approval required"
        case .backendNotConfigured: "Live generation is not configured"
        case .invalidRequest, .requestTooLarge: "This summary could not be sent"
        case .rateLimited: "Compass is busy"
        case .timedOut: "The request took too long"
        case .offline: "You appear to be offline"
        case .serviceUnavailable: "Live AI is temporarily unavailable"
        case .invalidResponse: "The response did not pass validation"
        case .persistence: "The Compass could not be saved"
        }
    }

    var detail: String {
        switch self {
        case .consentRequired:
            "Review the data summary and approve the secure transfer before generating."
        case .backendNotConfigured:
            "Use the private on-device fallback for now. No data has left this phone."
        case .invalidRequest:
            "The prepared summary is no longer valid. Return to the evidence screen and try again."
        case .requestTooLarge:
            "The prepared summary exceeded the privacy limit. Nothing was sent."
        case .rateLimited:
            "Wait a moment and retry. Your evidence and approval are unchanged."
        case .timedOut:
            "The service did not respond in time. You can retry or continue privately."
        case .offline:
            "Reconnect and retry, or create a clearly labeled private fallback."
        case .serviceUnavailable:
            "Your evidence is safe. Retry live generation or continue with the private fallback."
        case .invalidResponse:
            "\(AppBrand.name) rejected an answer that did not match your evidence. Nothing was saved."
        case .persistence:
            "The generated result was not stored. Your existing app data is unchanged."
        }
    }

    var canRetry: Bool {
        switch self {
        case .rateLimited, .timedOut, .offline, .serviceUnavailable:
            true
        default:
            false
        }
    }
}

final class CompassCoordinator: ObservableObject {
    @Published private(set) var state: CompassGenerationState = .idle
    private(set) var lastPreparation: CompassPreparation?

    private let generator: (any CompassGenerating)?

    var isConfigured: Bool { generator != nil }

    init(generator: (any CompassGenerating)?) {
        self.generator = generator
    }

    static func live(
        infoDictionary: [String: Any] = Bundle.main.infoDictionary ?? [:]
    ) -> CompassCoordinator {
        guard let endpoint = AIBackendConfiguration.endpoint(from: infoDictionary) else {
            return CompassCoordinator(generator: nil)
        }
        return CompassCoordinator(generator: CompassAPIClient(endpoint: endpoint))
    }

    func prepare(
        candidate: PatternCandidate,
        logs: [DailyLog],
        reflection: Reflection?,
        includeReflection: Bool,
        mode: CompassRequestMode = .live,
        requestID: UUID = UUID(),
        calendar: Calendar = .current
    ) throws -> CompassPreparation {
        try CompassContextBuilder.prepare(
            candidate: candidate,
            logs: logs,
            reflection: reflection,
            includeReflection: includeReflection,
            mode: mode,
            requestID: requestID,
            calendar: calendar
        )
    }

    @MainActor
    @discardableResult
    func generate(
        preparation: CompassPreparation,
        consentApproved: Bool,
        in context: ModelContext
    ) async -> GeneratedCompass? {
        guard consentApproved else {
            state = .failure(.consentRequired)
            return nil
        }
        guard let generator else {
            lastPreparation = preparation
            state = .failure(.backendNotConfigured)
            return nil
        }

        lastPreparation = preparation
        state = .generating

        do {
            let response = try await generator.generate(request: preparation.request)
            try Task.checkCancellation()

            switch response {
            case .compass:
                let envelope = try CompassResponseValidator.validate(
                    response,
                    for: preparation
                )
                let draft = try makeLiveDraft(
                    envelope: envelope,
                    preparation: preparation
                )
                try persist(draft, in: context)
                state = .generated
                return draft

            case .insufficientData(let message):
                try CompassResponseValidator.validateMessage(
                    message,
                    expectedKind: "insufficient_data",
                    expectedCode: "more_observations_needed",
                    requestID: preparation.request.requestId
                )
                state = .insufficientData
                return nil

            case .safetyRedirect(let message):
                try CompassResponseValidator.validateMessage(
                    message,
                    expectedKind: "safety_redirect",
                    expectedCode: "support_required",
                    requestID: preparation.request.requestId
                )
                state = .safetyRedirect
                return nil
            }
        } catch is CancellationError {
            state = .idle
            return nil
        } catch let error as CompassAPIClientError {
            state = .failure(map(error))
            return nil
        } catch is CompassResponseValidationError {
            state = .failure(.invalidResponse)
            return nil
        } catch {
            state = .failure(.serviceUnavailable)
            return nil
        }
    }

    @MainActor
    @discardableResult
    func retry(in context: ModelContext) async -> GeneratedCompass? {
        guard let lastPreparation else {
            state = .failure(.invalidRequest)
            return nil
        }
        return await generate(
            preparation: lastPreparation,
            consentApproved: true,
            in: context
        )
    }

    @MainActor
    @discardableResult
    func useLocalFallback(
        preparation: CompassPreparation,
        in context: ModelContext
    ) -> GeneratedCompass? {
        lastPreparation = preparation
        let draft = makeLocalFallback(preparation: preparation)

        do {
            try persist(draft, in: context)
            state = .generated
            return draft
        } catch {
            state = .failure(.persistence)
            return nil
        }
    }

    @MainActor
    func resetState() {
        state = .idle
    }

    @MainActor
    func showFailure(_ failure: CompassGenerationFailure) {
        state = .failure(failure)
    }
}

private extension CompassCoordinator {
    @MainActor
    func persist(_ draft: GeneratedCompass, in context: ModelContext) throws {
        guard !context.hasChanges else {
            throw CompassGenerationFailure.persistence
        }

        context.insert(draft)
        do {
            try context.save()
        } catch {
            context.rollback()
            throw CompassGenerationFailure.persistence
        }
    }

    func makeLiveDraft(
        envelope: CompassResponseEnvelope,
        preparation: CompassPreparation
    ) throws -> GeneratedCompass {
        let proposal = envelope.compass
        let supportingIDs = proposal.supportingEvidenceIds.compactMap {
            preparation.aliasToLogID[$0]
        }
        let counterIDs = proposal.counterEvidenceIds.compactMap {
            preparation.aliasToLogID[$0]
        }
        guard
            supportingIDs.count == proposal.supportingEvidenceIds.count,
            counterIDs.count == proposal.counterEvidenceIds.count
        else {
            throw CompassResponseValidationError.unknownEvidence
        }

        return GeneratedCompass(
            requestId: envelope.requestId,
            patternKind: preparation.patternKind,
            hypothesis: proposal.hypothesis,
            confidence: proposal.confidence,
            caveat: proposal.caveat,
            alternativeExplanation: proposal.alternativeExplanation,
            supportingEvidenceLogIDs: supportingIDs,
            counterEvidenceLogIDs: counterIDs,
            experimentTitle: proposal.experiment.title,
            ifCue: proposal.experiment.ifCue,
            thenAction: proposal.experiment.thenAction,
            fallback: proposal.experiment.fallbackAction,
            followUpQuestion: proposal.experiment.followUpQuestion,
            durationDays: proposal.experiment.durationDays,
            plannedOpportunityCount: proposal.experiment.opportunityCount,
            outcomeLogType: preparation.outcomeLogType,
            source: .live,
            reflectionIncluded: preparation.reflectionIncluded,
            generatedAt: parsedTimestamp(envelope.meta.generatedAt) ?? .now
        )
    }

    func makeLocalFallback(preparation: CompassPreparation) -> GeneratedCompass {
        let exposed = formatted(preparation.exposedOutcome.mean)
        let comparison = formatted(preparation.comparisonOutcome.mean)
        let candidate = preparation.request.candidates[0]

        return GeneratedCompass(
            requestId: preparation.request.requestId,
            patternKind: preparation.patternKind,
            hypothesis: "Outdoor time may be associated with lower same-day stress for you (\(exposed) versus \(comparison)).",
            confidence: .low,
            caveat: "This is a small personal pattern, not proof of cause. Stress may differ for many other reasons.",
            alternativeExplanation: "Workload, sleep, or the time of day may explain part of the difference.",
            supportingEvidenceLogIDs: candidate.supportingEvidenceIds.compactMap {
                preparation.aliasToLogID[$0]
            },
            counterEvidenceLogIDs: candidate.counterEvidenceIds.compactMap {
                preparation.aliasToLogID[$0]
            },
            experimentTitle: "Take a 15-minute outdoor reset",
            ifCue: "After lunch",
            thenAction: "Walk outside for at least 15 minutes",
            fallback: "Step outside for two quiet minutes",
            followUpQuestion: "Did outdoor time coincide with lower stress this week?",
            durationDays: 7,
            plannedOpportunityCount: 7,
            outcomeLogType: preparation.outcomeLogType,
            source: .localFallback,
            reflectionIncluded: false
        )
    }

    func map(_ error: CompassAPIClientError) -> CompassGenerationFailure {
        switch error {
        case .invalidEndpoint, .invalidInstallIdentifier:
            .backendNotConfigured
        case .requestTooLarge:
            .requestTooLarge
        case .invalidRequest:
            .invalidRequest
        case .rateLimited:
            .rateLimited
        case .timedOut:
            .timedOut
        case .offline:
            .offline
        case .serviceUnavailable, .server:
            .serviceUnavailable
        case .invalidResponse:
            .invalidResponse
        }
    }

    func parsedTimestamp(_ value: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: value) { return date }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: value)
    }

    func formatted(_ value: Double?) -> String {
        value?.formatted(.number.precision(.fractionLength(1))) ?? "lower"
    }
}
