import XCTest
@testable import LifeCompass

final class LocalInsightEngineTests: XCTestCase {
    func testHomeInsightIsDeterministicWithoutClientConfiguration() {
        XCTAssertEqual(
            LocalInsightEngine.homeInsight(goals: [], logs: [], actions: []),
            "Start with one small goal. The first clear step creates momentum."
        )
    }

    func testDashboardInsightsAreDeterministicWithoutClientConfiguration() {
        let activeDay = Date(timeIntervalSince1970: 1_767_268_800)
        let comparisonDay = Date(timeIntervalSince1970: 1_767_355_200)
        let moneyGoal = Goal(
            title: "Build savings",
            category: .money,
            goalType: .money,
            currentValue: 100,
            targetValue: 1_000,
            startValue: 0,
            unit: "₹",
            deadline: Date(timeIntervalSince1970: 1_800_000_000)
        )
        let logs = [
            DailyLog(
                date: activeDay,
                category: .mind,
                logType: .mood,
                value: 8,
                unit: "score"
            ),
            DailyLog(
                date: activeDay,
                category: .mind,
                logType: .outdoorTime,
                value: 1,
                unit: "done"
            ),
            DailyLog(
                date: comparisonDay,
                category: .mind,
                logType: .mood,
                value: 4,
                unit: "score"
            )
        ]
        let actions = [
            DailyAction(
                title: "Walk",
                category: .health,
                isCompleted: true,
                date: activeDay
            )
        ]

        XCTAssertEqual(
            LocalInsightEngine.dashboardInsights(
                goals: [moneyGoal],
                logs: logs,
                actions: actions
            ),
            [
                "Your mood is highest on days when you complete movement or outdoor time.",
                "Your money goal is slightly behind because savings were lower this week.",
                "Your health progress improves on days when you log workouts."
            ]
        )
    }

    func testSuggestedActionIsDeterministicWithoutClientConfiguration() {
        let goal = Goal(
            title: "Learn Swift",
            category: .growth,
            goalType: .consistency,
            currentValue: 0,
            targetValue: 20,
            startValue: 0,
            unit: "sessions",
            deadline: Date(timeIntervalSince1970: 1_800_000_000)
        )

        XCTAssertEqual(
            LocalInsightEngine.suggestedAction(for: goal),
            "Spend 20 focused minutes learning."
        )
    }
}
