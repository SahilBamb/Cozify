import SwiftUI

// MARK: - API Configuration

enum AIServiceError: LocalizedError {
    case missingAPIKey
    case noNetwork
    case imageConversionFailed
    case invalidResponse
    case apiError(String)
    case decodingFailed(String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "OpenAI API key not configured. Add your key in AIService."
        case .noNetwork:
            return "No internet connection. Please check your network and try again."
        case .imageConversionFailed:
            return "Failed to convert image for upload."
        case .invalidResponse:
            return "Received an invalid response from the API."
        case .apiError(let message):
            return "API error: \(message)"
        case .decodingFailed(let detail):
            return "Failed to parse response: \(detail)"
        }
    }
}

// MARK: - GPT Vision Response Models

struct VisionAnalysis: Codable {
    let roomType: String
    let transformationDescription: String
    let items: [VisionItem]
}

struct VisionItem: Codable {
    let name: String
    let category: String
    let description: String
    let estimatedPrice: String
    let searchQuery: String
}

// MARK: - OpenAI API Response Models

struct ChatCompletionResponse: Codable {
    let choices: [ChatChoice]
}

struct ChatChoice: Codable {
    let message: ChatMessage
}

struct ChatMessage: Codable {
    let content: String?
}

struct ImageEditResponse: Codable {
    let data: [ImageData]?
}

struct ImageData: Codable {
    let b64_json: String?
    let url: String?
}

enum RegenerateTweak {
    case same
    case moreLikeThis
    case lessLikeThis
}

// MARK: - AI Service

class AIService {
    static let shared = AIService()

    private static let apiKeyKey = "com.cozify.openai-api-key"

    var apiKey: String {
        get { UserDefaults.standard.string(forKey: Self.apiKeyKey) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: Self.apiKeyKey) }
    }

    var hasAPIKey: Bool { !apiKey.isEmpty }

    private let chatEndpoint = "https://api.openai.com/v1/chat/completions"
    private let imageEditEndpoint = "https://api.openai.com/v1/images/edits"

    private init() {}

    /// Full pipeline: analyze → get items → generate cozy image
    func transformSpace(image: UIImage, additionalImages: [UIImage] = [], style: CozyStyle? = nil, intensity: CozyIntensity = .cozy, budget: Double? = nil) async throws -> TransformationResult {
        guard !apiKey.isEmpty else { throw AIServiceError.missingAPIKey }

        let isConnected = await MainActor.run { NetworkMonitor.shared.isConnected }
        guard isConnected else { throw AIServiceError.noNetwork }

        let resized = resizeForAPI(image, maxDimension: 1024)

        guard let jpegData = resized.jpegData(compressionQuality: 0.8) else {
            throw AIServiceError.imageConversionFailed
        }

        let base64Image = jpegData.base64EncodedString()

        var allBase64Images = [base64Image]
        for extra in additionalImages {
            let resizedExtra = resizeForAPI(extra, maxDimension: 1024)
            if let data = resizedExtra.jpegData(compressionQuality: 0.8) {
                allBase64Images.append(data.base64EncodedString())
            }
        }

        let analysis = try await analyzeRoom(base64Images: allBase64Images, style: style, intensity: intensity, budget: budget)

        let transformedImage = try await generateCozyImage(
            base64Image: base64Image,
            description: analysis.transformationDescription,
            style: style
        )

        let cozyItems = analysis.items.map { item in
            let category = ItemCategory(rawValue: item.category) ?? .decor
            let searchTerms = item.searchQuery
                .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? item.name
            let amazonURL = "https://www.amazon.com/s?k=\(searchTerms)"

            return CozyItem(
                name: item.name,
                category: category,
                description: item.description,
                estimatedPrice: item.estimatedPrice,
                amazonSearchURL: amazonURL
            )
        }

        return TransformationResult(
            originalImage: image,
            transformedImage: transformedImage,
            items: cozyItems,
            roomType: analysis.roomType,
            cachedAnalysisDescription: analysis.transformationDescription
        )
    }

    /// Re-generate only the image using a cached analysis description (skips the Vision call).
    func regenerateImage(from result: TransformationResult, style: CozyStyle? = nil, tweak: RegenerateTweak = .same) async throws -> TransformationResult {
        guard !apiKey.isEmpty else { throw AIServiceError.missingAPIKey }

        let isConnected = await MainActor.run { NetworkMonitor.shared.isConnected }
        guard isConnected else { throw AIServiceError.noNetwork }

        let resized = resizeForAPI(result.originalImage, maxDimension: 1024)
        guard let jpegData = resized.jpegData(compressionQuality: 0.8) else {
            throw AIServiceError.imageConversionFailed
        }

        let base64Image = jpegData.base64EncodedString()

        var description = result.cachedAnalysisDescription ?? "Make this room cozier with warm lighting, soft textiles, and inviting decor."
        switch tweak {
        case .moreLikeThis:
            description += " Push the cozy elements even further — more warmth, more texture, more ambient lighting."
        case .lessLikeThis:
            description += " Dial back the coziness slightly — keep it warm but more subtle and understated."
        case .same:
            description += " Try a different creative interpretation with slightly different item placement."
        }

        let transformedImage = try await generateCozyImage(
            base64Image: base64Image,
            description: description,
            style: style
        )

        return TransformationResult(
            id: UUID(),
            originalImage: result.originalImage,
            transformedImage: transformedImage,
            items: result.items,
            roomType: result.roomType,
            cachedAnalysisDescription: result.cachedAnalysisDescription
        )
    }

    // MARK: - Step 1: Vision Analysis

    private func analyzeRoom(base64Images: [String], style: CozyStyle? = nil, intensity: CozyIntensity = .cozy, budget: Double? = nil) async throws -> VisionAnalysis {
        var systemPromptParts = [
            "You are a cozy interior design expert. Analyze the room in the photo(s) and suggest",
            "specific items that would make the space feel cozier, warmer, and more inviting.",
            "Think hygge: soft textures, warm lighting, natural materials, layered comfort."
        ]
        if base64Images.count > 1 {
            systemPromptParts.append("Multiple photos of the same room from different angles are provided — use all of them for a comprehensive analysis.")
        }
        if let style = style {
            systemPromptParts.append(style.systemPromptSnippet)
        }
        let systemPrompt = systemPromptParts.joined(separator: " ")

        let styleHint = style.map { "Style direction: \($0.name) — \($0.subtitle). " } ?? ""

        let userPrompt = """
        Reimagine this space to be much cozier! \(styleHint)Take a creative spin on it and add some \
        interesting cozy elements. Think warm throw blankets, ambient lighting, candles, \
        plush rugs, plants, and anything that makes a room feel like a warm hug.

        Respond with ONLY valid JSON in this exact format:
        {
          "roomType": "the type of room, e.g. Living Room, Bedroom, Office",
          "transformationDescription": "A vivid 2-3 sentence description of how you would \
        transform this specific room to be cozier. Be specific about placement, colors, and \
        textures. This will be used as a prompt to generate the transformed image.",
          "items": [
            {
              "name": "Specific product name a person could search for and buy",
              "category": "One of: Lighting, Textiles, Furniture, Decor, Plants, Rugs, Candles, Art",
              "description": "Brief description of why this item adds coziness and where it goes in the room",
              "estimatedPrice": "Price range like $25 - $45",
              "searchQuery": "specific amazon search terms to find this exact item"
            }
          ]
        }

        Suggest \(intensity.itemCountRange) items. Be specific with real product names that can actually be purchased. \
        The searchQuery should be specific enough to find the actual item on Amazon.\(budget.map { "\n\nIMPORTANT: The user has a budget of $\(Int($0)). Suggest items whose total estimated cost stays under $\(Int($0)). Prioritize value and mention the running total." } ?? "")
        """

        var contentParts: [[String: Any]] = base64Images.map { b64 in
            [
                "type": "image_url",
                "image_url": [
                    "url": "data:image/jpeg;base64,\(b64)",
                    "detail": "high"
                ] as [String: Any]
            ]
        }
        contentParts.append([
            "type": "text",
            "text": userPrompt
        ])

        let body: [String: Any] = [
            "model": "gpt-4o",
            "messages": [
                ["role": "system", "content": systemPrompt],
                [
                    "role": "user",
                    "content": contentParts
                ]
            ],
            "max_tokens": 2000,
            "temperature": intensity.temperature
        ]

        let data = try await makeRequest(to: chatEndpoint, body: body)
        let chatResponse = try JSONDecoder().decode(ChatCompletionResponse.self, from: data)

        guard let content = chatResponse.choices.first?.message.content else {
            throw AIServiceError.invalidResponse
        }

        // Strip markdown code fences if present
        let cleaned = content
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let jsonData = cleaned.data(using: .utf8) else {
            throw AIServiceError.decodingFailed("Could not convert response to data")
        }

        do {
            return try JSONDecoder().decode(VisionAnalysis.self, from: jsonData)
        } catch {
            throw AIServiceError.decodingFailed(error.localizedDescription)
        }
    }

    // MARK: - Step 2: Image Generation

    private func generateCozyImage(base64Image: String, description: String, style: CozyStyle? = nil) async throws -> UIImage {
        let styleDirective = style?.imagePromptSnippet ?? ""
        let prompt = """
        Reimagine this room to be much cozier and warmer. \(description) \
        \(styleDirective) \
        Keep the same room layout and structure but add all the cozy elements described. \
        Make the lighting warm and amber-toned. The result should feel like a hygge sanctuary — \
        inviting, soft, and deeply comfortable. Photorealistic style.
        """

        let body: [String: Any] = [
            "model": "gpt-image-1",
            "images": [
                ["image_url": "data:image/jpeg;base64,\(base64Image)"]
            ],
            "prompt": prompt,
            "n": 1,
            "size": "1024x1024",
            "quality": "high"
        ]

        let data = try await makeRequest(to: imageEditEndpoint, body: body)
        let imageResponse = try JSONDecoder().decode(ImageEditResponse.self, from: data)

        guard let first = imageResponse.data?.first else {
            throw AIServiceError.invalidResponse
        }

        if let b64String = first.b64_json,
           let imageData = Data(base64Encoded: b64String),
           let image = UIImage(data: imageData) {
            return image
        }

        if let urlString = first.url, let imageURL = URL(string: urlString) {
            let (imageData, urlResponse) = try await URLSession.shared.data(from: imageURL)
            if let http = urlResponse as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                throw AIServiceError.invalidResponse
            }
            guard let image = UIImage(data: imageData) else {
                throw AIServiceError.invalidResponse
            }
            return image
        }

        throw AIServiceError.invalidResponse
    }

    // MARK: - Networking

    private func makeRequest(to urlString: String, body: [String: Any]) async throws -> Data {
        guard let url = URL(string: urlString) else {
            throw AIServiceError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 120

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
            let errorBody = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw AIServiceError.apiError("HTTP \(httpResponse.statusCode): \(errorBody)")
        }

        return data
    }

    // MARK: - Helpers

    private func resizeForAPI(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        let scale = min(maxDimension / size.width, maxDimension / size.height, 1.0)
        if scale >= 1.0 { return image }

        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}
