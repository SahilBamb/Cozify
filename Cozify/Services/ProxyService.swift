import SwiftUI

// MARK: - Proxy Service

/// Routes API calls through a backend proxy server that manages
/// API keys and rate limiting, authenticating via the Apple Sign-In JWT.
/// Falls back to direct AIService calls when the proxy isn't configured.
class ProxyService {
    static let shared = ProxyService()

    private static let baseURLKey = "com.cozify.proxy-base-url"

    var proxyBaseURL: String {
        get { UserDefaults.standard.string(forKey: Self.baseURLKey) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: Self.baseURLKey) }
    }

    var isConfigured: Bool {
        !proxyBaseURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private init() {}

    // MARK: - Proxy Endpoints

    /// Analyze room via proxy or fall back to direct AIService.
    func analyzeRoom(imageData: Data) async throws -> VisionAnalysis {
        guard isConfigured else {
            return try await analyzeRoomDirect(imageData: imageData)
        }

        let url = try buildURL(path: "/api/analyze")
        var request = try authenticatedRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        let payload: [String: Any] = [
            "image": imageData.base64EncodedString()
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)

        let (data, response) = try await URLSession.shared.data(for: request)
        try validateHTTPResponse(response, data: data)

        return try JSONDecoder().decode(VisionAnalysis.self, from: data)
    }

    /// Generate cozy image via proxy or fall back to direct AIService.
    func generateImage(imageData: Data, description: String) async throws -> UIImage {
        guard isConfigured else {
            return try await generateImageDirect(imageData: imageData, description: description)
        }

        let url = try buildURL(path: "/api/generate")
        var request = try authenticatedRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        let payload: [String: Any] = [
            "image": imageData.base64EncodedString(),
            "description": description
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)

        let (data, response) = try await URLSession.shared.data(for: request)
        try validateHTTPResponse(response, data: data)

        // Proxy returns JSON with a base64 image field
        let decoded = try JSONDecoder().decode(ProxyImageResponse.self, from: data)
        guard let imgData = Data(base64Encoded: decoded.image),
              let image = UIImage(data: imgData) else {
            throw ProxyError.invalidImageData
        }
        return image
    }

    // MARK: - Direct Fallbacks (via AIService)

    private func analyzeRoomDirect(imageData: Data) async throws -> VisionAnalysis {
        guard let image = UIImage(data: imageData) else {
            throw ProxyError.invalidImageData
        }
        let result = try await AIService.shared.transformSpace(image: image)
        return VisionAnalysis(
            roomType: result.roomType,
            transformationDescription: result.cachedAnalysisDescription ?? "",
            items: result.items.map { item in
                VisionItem(
                    name: item.name,
                    category: item.category.rawValue,
                    description: item.description,
                    estimatedPrice: item.estimatedPrice,
                    searchQuery: item.name
                )
            }
        )
    }

    private func generateImageDirect(imageData: Data, description: String) async throws -> UIImage {
        guard let original = UIImage(data: imageData) else {
            throw ProxyError.invalidImageData
        }
        let placeholder = TransformationResult(originalImage: original, cachedAnalysisDescription: description)
        let result = try await AIService.shared.regenerateImage(from: placeholder)
        guard let transformed = result.transformedImage else {
            throw ProxyError.generationFailed
        }
        return transformed
    }

    // MARK: - Networking Helpers

    private func buildURL(path: String) throws -> URL {
        let base = proxyBaseURL.trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard let url = URL(string: "\(base)\(path)") else {
            throw ProxyError.invalidURL
        }
        return url
    }

    private func authenticatedRequest(url: URL) throws -> URLRequest {
        var request = URLRequest(url: url)
        request.timeoutInterval = 120

        if let userID = UserDefaults.standard.string(forKey: "com.cozify.user-id") {
            request.addValue("Bearer \(userID)", forHTTPHeaderField: "Authorization")
        }
        return request
    }

    private func validateHTTPResponse(_ response: URLResponse, data: Data) throws {
        guard let http = response as? HTTPURLResponse else {
            throw ProxyError.invalidResponse
        }
        guard (200...299).contains(http.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw ProxyError.serverError(statusCode: http.statusCode, message: body)
        }
    }
}

// MARK: - Proxy Response Models

private struct ProxyImageResponse: Codable {
    let image: String
}

// MARK: - Proxy Errors

enum ProxyError: LocalizedError {
    case invalidURL
    case invalidResponse
    case invalidImageData
    case generationFailed
    case serverError(statusCode: Int, message: String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid proxy server URL."
        case .invalidResponse:
            return "Invalid response from proxy server."
        case .invalidImageData:
            return "Could not process image data."
        case .generationFailed:
            return "Image generation failed."
        case .serverError(let code, let message):
            return "Proxy error (HTTP \(code)): \(message)"
        }
    }
}
