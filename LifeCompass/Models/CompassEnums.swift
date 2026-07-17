import Foundation

enum PatternKind: String, Codable {
    case outdoorTimeAndStress
}

enum OutcomeDirection: String, Codable {
    case lowerIsBetter
    case higherIsBetter
}

enum CompassConfidence: String, Codable {
    case low
    case medium
    case high
}

enum ExperimentVerdict: String, Codable {
    case promising
    case notSupported
    case inconclusive
}

enum ExperimentVerdictReason: String, Codable {
    case experimentInProgress
    case cancelled
    case invalidConfiguration
    case insufficientAdherence
    case insufficientBaselineOutcomes
    case insufficientExperimentOutcomes
    case meaningfulImprovement
    case belowMeaningfulChange
    case oppositeDirection
}

enum ExperimentDecision: String, Codable {
    case keep
    case tweak
    case collectMore
    case stop
}

enum CompassSource: String, Codable {
    case live
    case demoFallback
    case localFallback
}

enum PatternEvidenceIssue: String, Equatable {
    case invalidWindow
    case insufficientTotalOutcomeDays
    case insufficientExposedOutcomeDays
    case insufficientComparisonOutcomeDays
    case improvementBelowThreshold
}
