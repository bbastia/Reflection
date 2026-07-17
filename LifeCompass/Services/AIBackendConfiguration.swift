import Foundation

enum AIBackendConfiguration {
    static func endpoint(from infoDictionary: [String: Any]) -> URL? {
        guard let rawValue = infoDictionary["AIBackendBaseURL"] as? String else {
            return nil
        }

        let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard
            !trimmed.isEmpty,
            !trimmed.contains("$("),
            let baseURL = URL(string: trimmed),
            baseURL.scheme?.lowercased() == "https",
            let host = baseURL.host.map(normalizedHost),
            !host.isEmpty,
            host != "openai.com",
            !host.hasSuffix(".openai.com")
        else {
            return nil
        }

        return compassEndpoint(baseURL: baseURL)
    }

    static func normalizedHost(_ host: String) -> String {
        var normalized = host.lowercased()
        while normalized.last == "." {
            normalized.removeLast()
        }
        return normalized
    }

    static func compassEndpoint(baseURL: URL) -> URL {
        baseURL
            .appendingPathComponent("api")
            .appendingPathComponent("v1")
            .appendingPathComponent("compass")
    }
}
