import Foundation
import SwiftData

@Model
final class CompassLearning {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var experimentId: UUID
    var patternKind: PatternKind
    var verdict: ExperimentVerdict
    var decision: ExperimentDecision
    var title: String
    var summary: String
    var baselineMean: Double?
    var experimentMean: Double?
    var baselineSampleCount: Int
    var experimentSampleCount: Int
    var adherenceRate: Double
    var improvementDelta: Double?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        experimentId: UUID,
        patternKind: PatternKind,
        verdict: ExperimentVerdict,
        decision: ExperimentDecision,
        title: String,
        summary: String,
        baselineMean: Double?,
        experimentMean: Double?,
        baselineSampleCount: Int,
        experimentSampleCount: Int,
        adherenceRate: Double,
        improvementDelta: Double?,
        createdAt: Date = .now
    ) {
        self.id = id
        self.experimentId = experimentId
        self.patternKind = patternKind
        self.verdict = verdict
        self.decision = decision
        self.title = title
        self.summary = summary
        self.baselineMean = baselineMean
        self.experimentMean = experimentMean
        self.baselineSampleCount = baselineSampleCount
        self.experimentSampleCount = experimentSampleCount
        self.adherenceRate = adherenceRate
        self.improvementDelta = improvementDelta
        self.createdAt = createdAt
    }
}
