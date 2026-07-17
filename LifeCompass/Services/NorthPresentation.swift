import Foundation

enum NorthSemanticRole: Equatable {
    case primary
    case success
    case warning
    case destructive
    case neutral
}

struct NorthVerdictPresentation: Equatable {
    let title: String
    let detail: String
    let symbol: String
    let role: NorthSemanticRole
}

struct NorthProgressPresentation: Equatable {
    let fraction: Double
    let accessibilityValue: String
}

enum NorthPresentation {
    static func verdict(_ verdict: ExperimentVerdict) -> NorthVerdictPresentation {
        switch verdict {
        case .promising:
            NorthVerdictPresentation(
                title: "Promising",
                detail: "This small experiment may be worth keeping or testing again.",
                symbol: "sparkles",
                role: .success
            )
        case .notSupported:
            NorthVerdictPresentation(
                title: "Not supported",
                detail: "The recorded outcomes did not support this hypothesis in this experiment.",
                symbol: "arrow.trianglehead.2.clockwise.rotate.90",
                role: .destructive
            )
        case .inconclusive:
            NorthVerdictPresentation(
                title: "Inconclusive",
                detail: "There is not enough consistent evidence to draw a clear lesson yet.",
                symbol: "ellipsis",
                role: .neutral
            )
        }
    }

    static func evidenceProgress(total: Int, required: Int) -> NorthProgressPresentation {
        let safeTotal = max(0, total)
        let safeRequired = max(1, required)
        let fraction = min(max(Double(safeTotal) / Double(safeRequired), 0), 1)

        return NorthProgressPresentation(
            fraction: fraction,
            accessibilityValue: "\(safeTotal) of \(safeRequired) required days"
        )
    }

    static func categorySummary(_ values: [GoalCategory: Double]) -> String {
        GoalCategory.allCases
            .compactMap { category -> String? in
                guard let value = values[category] else { return nil }
                let percent = Int((value.clamped() * 100).rounded())
                return "\(category.title) \(percent) percent"
            }
            .joined(separator: ", ")
    }
}
