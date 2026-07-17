import XCTest
@testable import LifeCompass

final class AIBackendConfigurationTests: XCTestCase {
    func testEndpointRequiresHTTPS() {
        XCTAssertNil(
            AIBackendConfiguration.endpoint(
                from: ["AIBackendBaseURL": "http://example.com"]
            )
        )

        XCTAssertEqual(
            AIBackendConfiguration.endpoint(
                from: ["AIBackendBaseURL": "https://example.com"]
            )?.absoluteString,
            "https://example.com/api/v1/compass"
        )
    }

    func testEndpointRejectsEmptyPlaceholderAndDirectOpenAIHost() {
        let directOpenAIHost = ["https://api", "openai.com/v1"].joined(separator: ".")
        let rejectedValues = [
            "",
            "   ",
            "$(AI_BACKEND_BASE_URL)",
            directOpenAIHost
        ]

        for value in rejectedValues {
            XCTAssertNil(
                AIBackendConfiguration.endpoint(
                    from: ["AIBackendBaseURL": value]
                ),
                "Expected \(value) to be rejected"
            )
        }
    }

    func testEndpointRejectsDirectOpenAIHostWithTrailingDNSDot() {
        let canonicalProviderHost = ["api", "openai", "com"].joined(separator: ".")
        let trailingDotProviderHost = canonicalProviderHost + "."
        let trailingDotProviderURL = "https://\(trailingDotProviderHost)/v1"

        XCTAssertEqual(
            AIBackendConfiguration.normalizedHost(trailingDotProviderHost),
            canonicalProviderHost
        )
        XCTAssertNil(
            AIBackendConfiguration.endpoint(
                from: ["AIBackendBaseURL": trailingDotProviderURL]
            )
        )
    }

    func testEndpointAppendsCompassPathWithoutLosingBasePath() {
        let baseURL = URL(string: "https://example.com/lifecompass/")!

        XCTAssertEqual(
            AIBackendConfiguration.compassEndpoint(baseURL: baseURL).absoluteString,
            "https://example.com/lifecompass/api/v1/compass"
        )
        XCTAssertEqual(
            AIBackendConfiguration.endpoint(
                from: ["AIBackendBaseURL": baseURL.absoluteString]
            ),
            AIBackendConfiguration.compassEndpoint(baseURL: baseURL)
        )
    }
}
