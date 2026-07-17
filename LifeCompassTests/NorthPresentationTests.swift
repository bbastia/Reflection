import XCTest
@testable import LifeCompass

final class NorthPresentationTests: XCTestCase {
    func testVerdictCopyPreservesUncertainty() {
        XCTAssertEqual(NorthPresentation.verdict(.promising).title, "Promising")
        XCTAssertTrue(NorthPresentation.verdict(.promising).detail.contains("may"))
        XCTAssertEqual(NorthPresentation.verdict(.notSupported).title, "Not supported")
        XCTAssertEqual(NorthPresentation.verdict(.inconclusive).title, "Inconclusive")
    }

    func testEvidenceProgressClampsAtOne() {
        let value = NorthPresentation.evidenceProgress(total: 12, required: 8)

        XCTAssertEqual(value.fraction, 1)
        XCTAssertEqual(value.accessibilityValue, "12 of 8 required days")
    }

    func testCategorySummaryNamesAllValues() {
        let text = NorthPresentation.categorySummary([
            .health: 0.4,
            .money: 0.5,
            .mind: 0.6,
        ])

        XCTAssertTrue(text.contains("Health 40 percent"))
        XCTAssertTrue(text.contains("Money 50 percent"))
        XCTAssertTrue(text.contains("Mind 60 percent"))
    }
}
