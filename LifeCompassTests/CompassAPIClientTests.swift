import XCTest
@testable import LifeCompass

final class CompassAPIClientTests: XCTestCase {
    override func tearDown() {
        TestURLProtocol.handler = nil
        TestURLProtocol.capturedRequest = nil
        TestURLProtocol.capturedBody = nil
        super.tearDown()
    }

    func testClientSendsPOSTJSONHeadersAndDecodesCompass() async throws {
        let request = makeRequest()
        let responseBody = makeCompassResponse(requestID: request.requestId)
        TestURLProtocol.handler = { request in
            (
                HTTPURLResponse(
                    url: request.url!,
                    statusCode: 200,
                    httpVersion: nil,
                    headerFields: ["Content-Type": "application/json; charset=utf-8"]
                )!,
                responseBody
            )
        }
        let client = makeClient()

        let response = try await client.generate(request: request)

        guard case .compass(let envelope) = response else {
            return XCTFail("Expected a compass response")
        }
        XCTAssertEqual(envelope.requestId, request.requestId)
        XCTAssertEqual(TestURLProtocol.capturedRequest?.httpMethod, "POST")
        XCTAssertEqual(
            TestURLProtocol.capturedRequest?.value(forHTTPHeaderField: "Content-Type"),
            "application/json"
        )
        XCTAssertEqual(
            TestURLProtocol.capturedRequest?.value(forHTTPHeaderField: "X-LifeCompass-Install-ID"),
            "test-install-id"
        )
        let decoded = try JSONDecoder().decode(
            CompassRequest.self,
            from: try XCTUnwrap(TestURLProtocol.capturedBody)
        )
        XCTAssertEqual(decoded, request)
    }

    func testClientMapsRateLimitTimeoutMalformedAndServerErrors() async {
        let request = makeRequest()
        let cases: [(Int, Data, CompassAPIClientError)] = [
            (429, Data(#"{"code":"rate_limited"}"#.utf8), .rateLimited),
            (504, Data(#"{"code":"ai_timeout"}"#.utf8), .timedOut),
            (503, Data(#"{"code":"ai_disabled"}"#.utf8), .serviceUnavailable),
            (500, Data(#"{"code":"unknown"}"#.utf8), .server(status: 500))
        ]

        for (status, data, expected) in cases {
            TestURLProtocol.handler = { request in
                (
                    HTTPURLResponse(
                        url: request.url!,
                        statusCode: status,
                        httpVersion: nil,
                        headerFields: ["Content-Type": "application/json"]
                    )!,
                    data
                )
            }
            do {
                _ = try await makeClient().generate(request: request)
                XCTFail("Expected status \(status) to fail")
            } catch let error as CompassAPIClientError {
                XCTAssertEqual(error, expected)
            } catch {
                XCTFail("Unexpected error: \(error)")
            }
        }

        TestURLProtocol.handler = { request in
            (
                HTTPURLResponse(
                    url: request.url!,
                    statusCode: 200,
                    httpVersion: nil,
                    headerFields: ["Content-Type": "application/json"]
                )!,
                Data("not-json".utf8)
            )
        }
        do {
            _ = try await makeClient().generate(request: request)
            XCTFail("Expected malformed JSON to fail")
        } catch let error as CompassAPIClientError {
            XCTAssertEqual(error, .invalidResponse)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testClientRejectsNonHTTPSAndDirectProviderEndpoints() async {
        let request = makeRequest()
        let invalidEndpoints = [
            URL(string: "http://example.com/api/v1/compass")!,
            URL(string: "https://api.openai.com/v1/responses")!
        ]

        for endpoint in invalidEndpoints {
            do {
                _ = try await CompassAPIClient(
                    endpoint: endpoint,
                    session: makeSession(),
                    installIdentifier: "test-install-id"
                ).generate(request: request)
                XCTFail("Expected endpoint to be rejected")
            } catch let error as CompassAPIClientError {
                XCTAssertEqual(error, .invalidEndpoint)
            } catch {
                XCTFail("Unexpected error: \(error)")
            }
        }
    }
}

private extension CompassAPIClientTests {
    func makeClient() -> CompassAPIClient {
        CompassAPIClient(
            endpoint: URL(string: "https://example.com/api/v1/compass")!,
            session: makeSession(),
            installIdentifier: "test-install-id",
            timeout: 2
        )
    }

    func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [TestURLProtocol.self]
        return URLSession(configuration: configuration)
    }

    func makeRequest() -> CompassRequest {
        CompassRequest(
            schemaVersion: "1",
            requestId: UUID(uuidString: "AAAAAAAA-BBBB-4CCC-8DDD-EEEEEEEEEEEE")!,
            mode: .live,
            window: CompassWindow(start: "2026-07-01", end: "2026-07-10", observedDays: 8),
            consent: CompassConsent(reflectionTextIncluded: false),
            metrics: [
                CompassMetric(id: "m1", kind: .stressAverage, value: 4, unit: .scoreOneToTen, sampleCount: 3)
            ],
            evidence: [
                CompassEvidence(id: "e1", date: "2026-07-01", kind: .outdoorTimeWithStress, summary: "Outdoor time logged; same-day stress 4.0/10."),
                CompassEvidence(id: "e2", date: "2026-07-02", kind: .comparisonDay, summary: "No outdoor time logged; stress 7.0/10.")
            ],
            candidates: [
                CompassCandidate(
                    id: "c1",
                    kind: .outdoorTimeAndStress,
                    hypothesisSeed: "Outdoor time was associated with lower same-day stress.",
                    supportingEvidenceIds: ["e1"],
                    counterEvidenceIds: ["e2"],
                    metricIds: ["m1"],
                    coverage: CompassCoverage(observedDays: 8, eligibleDays: 9)
                )
            ],
            reflection: nil
        )
    }

    func makeCompassResponse(requestID: UUID) -> Data {
        Data(
            """
            {
              "schemaVersion":"1",
              "requestId":"\(requestID.uuidString)",
              "kind":"compass",
              "compass":{
                "selectedCandidateId":"c1",
                "hypothesis":"Outdoor time may be associated with lower same-day stress.",
                "confidence":"medium",
                "caveat":"This is an association, not proof of cause.",
                "alternativeExplanation":"Workload or sleep may explain part of the difference.",
                "supportingEvidenceIds":["e1"],
                "counterEvidenceIds":["e2"],
                "experiment":{
                  "title":"Take a short outdoor reset",
                  "ifCue":"After lunch",
                  "thenAction":"Walk outside for ten minutes",
                  "fallbackAction":"Step outside for two minutes",
                  "durationDays":7,
                  "opportunityCount":7,
                  "successMetricId":"m1",
                  "followUpQuestion":"Did outdoor time coincide with lower stress this week?"
                }
              },
              "meta":{"source":"live","generatedAt":"2026-07-17T10:00:00.000Z"}
            }
            """.utf8
        )
    }
}

private final class TestURLProtocol: URLProtocol {
    static var handler: ((URLRequest) throws -> (HTTPURLResponse, Data))?
    static var capturedRequest: URLRequest?
    static var capturedBody: Data?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.capturedRequest = request
        Self.capturedBody = request.httpBody ?? Self.readBody(from: request.httpBodyStream)
        do {
            let (response, data) = try XCTUnwrap(Self.handler)(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}

    private static func readBody(from stream: InputStream?) -> Data? {
        guard let stream else { return nil }

        stream.open()
        defer { stream.close() }

        var body = Data()
        var buffer = [UInt8](repeating: 0, count: 4_096)
        while stream.hasBytesAvailable {
            let count = stream.read(&buffer, maxLength: buffer.count)
            guard count >= 0 else { return nil }
            guard count > 0 else { break }
            body.append(contentsOf: buffer[0..<count])
        }
        return body
    }
}
