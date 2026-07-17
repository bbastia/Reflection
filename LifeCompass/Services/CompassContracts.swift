import Foundation

let compassSchemaVersion = "1"

enum CompassRequestMode: String, Codable, Equatable, Sendable {
    case live
    case judgeDemo = "judge_demo"
}

struct CompassWindow: Codable, Equatable, Sendable {
    let start: String
    let end: String
    let observedDays: Int
}

struct CompassConsent: Codable, Equatable, Sendable {
    let reflectionTextIncluded: Bool
}

enum CompassMetricKind: String, Codable, Equatable, Sendable {
    case stressAverage = "stress_average"
}

enum CompassMetricUnit: String, Codable, Equatable, Sendable {
    case scoreOneToTen = "score_1_10"
}

struct CompassMetric: Codable, Equatable, Sendable {
    let id: String
    let kind: CompassMetricKind
    let value: Double
    let unit: CompassMetricUnit
    let sampleCount: Int
}

enum CompassEvidenceKind: String, Codable, Equatable, Sendable {
    case outdoorTimeWithStress = "outdoor_time_with_stress"
    case comparisonDay = "comparison_day"
}

struct CompassEvidence: Codable, Equatable, Sendable {
    let id: String
    let date: String
    let kind: CompassEvidenceKind
    let summary: String
}

enum CompassCandidateKind: String, Codable, Equatable, Sendable {
    case outdoorTimeAndStress = "outdoor_time_and_stress"
}

struct CompassCoverage: Codable, Equatable, Sendable {
    let observedDays: Int
    let eligibleDays: Int
}

struct CompassCandidate: Codable, Equatable, Sendable {
    let id: String
    let kind: CompassCandidateKind
    let hypothesisSeed: String
    let supportingEvidenceIds: [String]
    let counterEvidenceIds: [String]
    let metricIds: [String]
    let coverage: CompassCoverage
}

struct CompassReflectionContext: Codable, Equatable, Sendable {
    let wentWell: String
    let blockers: String
    let nextFocus: String
}

struct CompassRequest: Codable, Equatable, Sendable {
    let schemaVersion: String
    let requestId: UUID
    let mode: CompassRequestMode
    let window: CompassWindow
    let consent: CompassConsent
    let metrics: [CompassMetric]
    let evidence: [CompassEvidence]
    let candidates: [CompassCandidate]
    let reflection: CompassReflectionContext?
}

struct CompassExperimentProposal: Codable, Equatable, Sendable {
    let title: String
    let ifCue: String
    let thenAction: String
    let fallbackAction: String
    let durationDays: Int
    let opportunityCount: Int
    let successMetricId: String
    let followUpQuestion: String
}

struct CompassProposal: Codable, Equatable, Sendable {
    let selectedCandidateId: String
    let hypothesis: String
    let confidence: CompassConfidence
    let caveat: String
    let alternativeExplanation: String
    let supportingEvidenceIds: [String]
    let counterEvidenceIds: [String]
    let experiment: CompassExperimentProposal
}

struct CompassResponseMeta: Codable, Equatable, Sendable {
    let source: String
    let generatedAt: String
}

struct CompassResponseEnvelope: Codable, Equatable, Sendable {
    let schemaVersion: String
    let requestId: UUID
    let kind: String
    let compass: CompassProposal
    let meta: CompassResponseMeta
}

struct CompassMessageResponse: Codable, Equatable, Sendable {
    let schemaVersion: String
    let requestId: UUID
    let kind: String
    let messageCode: String
}

enum CompassResponse: Codable, Equatable, Sendable {
    case compass(CompassResponseEnvelope)
    case insufficientData(CompassMessageResponse)
    case safetyRedirect(CompassMessageResponse)

    private enum CodingKeys: String, CodingKey {
        case kind
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try container.decode(String.self, forKey: .kind)

        switch kind {
        case "compass":
            self = .compass(try CompassResponseEnvelope(from: decoder))
        case "insufficient_data":
            self = .insufficientData(try CompassMessageResponse(from: decoder))
        case "safety_redirect":
            self = .safetyRedirect(try CompassMessageResponse(from: decoder))
        default:
            throw DecodingError.dataCorruptedError(
                forKey: .kind,
                in: container,
                debugDescription: "Unsupported Compass response kind."
            )
        }
    }

    func encode(to encoder: Encoder) throws {
        switch self {
        case .compass(let envelope):
            try envelope.encode(to: encoder)
        case .insufficientData(let response), .safetyRedirect(let response):
            try response.encode(to: encoder)
        }
    }
}

protocol CompassGenerating {
    func generate(request: CompassRequest) async throws -> CompassResponse
}

struct CompassPreparation: Equatable {
    let request: CompassRequest
    let aliasToLogID: [String: UUID]
    let patternKind: PatternKind
    let outcomeLogType: LogType
    let exposedOutcome: MetricSummary
    let comparisonOutcome: MetricSummary
    let reflectionIncluded: Bool
}
