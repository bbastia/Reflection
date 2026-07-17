import Foundation

enum CompassAPIClientError: Error, Equatable {
    case invalidEndpoint
    case invalidInstallIdentifier
    case requestTooLarge
    case invalidRequest
    case rateLimited
    case timedOut
    case offline
    case serviceUnavailable
    case invalidResponse
    case server(status: Int)
}

struct CompassAPIClient: CompassGenerating {
    private struct ApplicationError: Decodable {
        let code: String
    }

    let endpoint: URL
    let session: URLSession
    let installIdentifier: String
    let timeout: TimeInterval

    init(
        endpoint: URL,
        session: URLSession = .shared,
        installIdentifier: String = CompassInstallIdentifier.current(),
        timeout: TimeInterval = 25
    ) {
        self.endpoint = endpoint
        self.session = session
        self.installIdentifier = installIdentifier
        self.timeout = timeout
    }

    func generate(request: CompassRequest) async throws -> CompassResponse {
        guard
            endpoint.scheme?.lowercased() == "https",
            let host = endpoint.host,
            !host.isEmpty,
            AIBackendConfiguration.normalizedHost(host) != "openai.com",
            !AIBackendConfiguration.normalizedHost(host).hasSuffix(".openai.com")
        else {
            throw CompassAPIClientError.invalidEndpoint
        }
        guard !installIdentifier.isEmpty, installIdentifier.utf8.count <= 128 else {
            throw CompassAPIClientError.invalidInstallIdentifier
        }

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let body: Data
        do {
            body = try encoder.encode(request)
        } catch {
            throw CompassAPIClientError.invalidRequest
        }
        guard body.count <= CompassContextBuilder.maximumRequestBytes else {
            throw CompassAPIClientError.requestTooLarge
        }

        var urlRequest = URLRequest(url: endpoint)
        urlRequest.httpMethod = "POST"
        urlRequest.httpBody = body
        urlRequest.timeoutInterval = timeout
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")
        urlRequest.setValue(installIdentifier, forHTTPHeaderField: "X-LifeCompass-Install-ID")
        urlRequest.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch is CancellationError {
            throw CancellationError()
        } catch let error as URLError {
            switch error.code {
            case .cancelled:
                throw CancellationError()
            case .timedOut:
                throw CompassAPIClientError.timedOut
            case .notConnectedToInternet, .networkConnectionLost, .cannotConnectToHost,
                 .cannotFindHost, .dnsLookupFailed:
                throw CompassAPIClientError.offline
            default:
                throw CompassAPIClientError.serviceUnavailable
            }
        } catch {
            throw CompassAPIClientError.serviceUnavailable
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw CompassAPIClientError.invalidResponse
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            throw mapError(status: httpResponse.statusCode, data: data)
        }
        guard
            let contentType = httpResponse.value(forHTTPHeaderField: "Content-Type")?.lowercased(),
            contentType.hasPrefix("application/json")
        else {
            throw CompassAPIClientError.invalidResponse
        }

        do {
            return try JSONDecoder().decode(CompassResponse.self, from: data)
        } catch {
            throw CompassAPIClientError.invalidResponse
        }
    }
}

private extension CompassAPIClient {
    func mapError(status: Int, data: Data) -> CompassAPIClientError {
        let code = try? JSONDecoder().decode(ApplicationError.self, from: data).code

        switch (status, code) {
        case (400, _), (405, _), (415, _):
            return .invalidRequest
        case (413, _):
            return .requestTooLarge
        case (429, _), (_, "rate_limited"):
            return .rateLimited
        case (504, _), (_, "ai_timeout"):
            return .timedOut
        case (502, _), (503, _), (_, "ai_unavailable"), (_, "ai_disabled"),
             (_, "ai_not_configured"), (_, "invalid_model_output"):
            return .serviceUnavailable
        default:
            return .server(status: status)
        }
    }
}

enum CompassInstallIdentifier {
    private static let storageKey = "lifeCompassAnonymousInstallIdentifier"

    static func current(defaults: UserDefaults = .standard) -> String {
        if let existing = defaults.string(forKey: storageKey),
           !existing.isEmpty,
           existing.utf8.count <= 128 {
            return existing
        }

        let created = UUID().uuidString.lowercased()
        defaults.set(created, forKey: storageKey)
        return created
    }
}
