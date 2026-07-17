import Foundation
import SwiftData

@Model
final class GeneratedCompass {
    @Attribute(.unique) var id: UUID
    var requestId: UUID
    var patternKind: PatternKind
    var hypothesis: String
    var confidence: CompassConfidence
    var caveat: String
    var alternativeExplanation: String
    private var supportingEvidenceLogIDsData: Data
    private var counterEvidenceLogIDsData: Data
    var experimentTitle: String
    var ifCue: String
    var thenAction: String
    var fallback: String
    var followUpQuestion: String
    var durationDays: Int
    var plannedOpportunityCount: Int
    var outcomeLogType: LogType
    var source: CompassSource
    var reflectionIncluded: Bool
    var generatedAt: Date

    var supportingEvidenceLogIDs: [UUID] {
        get { Self.decodeUUIDs(from: supportingEvidenceLogIDsData) }
        set { supportingEvidenceLogIDsData = Self.encodeUUIDs(newValue) }
    }

    var counterEvidenceLogIDs: [UUID] {
        get { Self.decodeUUIDs(from: counterEvidenceLogIDsData) }
        set { counterEvidenceLogIDsData = Self.encodeUUIDs(newValue) }
    }

    init(
        id: UUID = UUID(),
        requestId: UUID,
        patternKind: PatternKind,
        hypothesis: String,
        confidence: CompassConfidence,
        caveat: String,
        alternativeExplanation: String,
        supportingEvidenceLogIDs: [UUID],
        counterEvidenceLogIDs: [UUID],
        experimentTitle: String,
        ifCue: String,
        thenAction: String,
        fallback: String,
        followUpQuestion: String,
        durationDays: Int,
        plannedOpportunityCount: Int,
        outcomeLogType: LogType,
        source: CompassSource,
        reflectionIncluded: Bool,
        generatedAt: Date = .now
    ) {
        self.id = id
        self.requestId = requestId
        self.patternKind = patternKind
        self.hypothesis = hypothesis
        self.confidence = confidence
        self.caveat = caveat
        self.alternativeExplanation = alternativeExplanation
        self.supportingEvidenceLogIDsData = Self.encodeUUIDs(supportingEvidenceLogIDs)
        self.counterEvidenceLogIDsData = Self.encodeUUIDs(counterEvidenceLogIDs)
        self.experimentTitle = experimentTitle
        self.ifCue = ifCue
        self.thenAction = thenAction
        self.fallback = fallback
        self.followUpQuestion = followUpQuestion
        self.durationDays = durationDays
        self.plannedOpportunityCount = plannedOpportunityCount
        self.outcomeLogType = outcomeLogType
        self.source = source
        self.reflectionIncluded = reflectionIncluded
        self.generatedAt = generatedAt
    }
}

private extension GeneratedCompass {
    static func encodeUUIDs(_ ids: [UUID]) -> Data {
        (try? JSONEncoder().encode(ids.map(\.uuidString))) ?? Data()
    }

    static func decodeUUIDs(from data: Data) -> [UUID] {
        guard let strings = try? JSONDecoder().decode([String].self, from: data) else {
            return []
        }
        return strings.compactMap(UUID.init(uuidString:))
    }
}
