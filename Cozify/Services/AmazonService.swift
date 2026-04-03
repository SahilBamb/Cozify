import Foundation
import CryptoKit

// MARK: - Amazon Product Model

struct AmazonProduct: Identifiable, Equatable {
    let asin: String
    let title: String
    let productURL: String
    let imageURL: String?
    let currentPrice: String?
    let listPrice: String?
    let rating: Double?
    let reviewCount: Int?
    let isPrime: Bool

    var id: String { asin }

    var productLink: URL? { URL(string: productURL) }
    var imageLink: URL? { imageURL.flatMap { URL(string: $0) } }
}

// MARK: - Amazon Service Error

enum AmazonServiceError: LocalizedError {
    case missingCredentials
    case invalidResponse
    case apiError(String)
    case decodingFailed(String)
    case signingFailed
    case noResults

    var errorDescription: String? {
        switch self {
        case .missingCredentials:
            return "Amazon PA-API credentials not configured. Add your keys in Settings."
        case .invalidResponse:
            return "Received an invalid response from Amazon."
        case .apiError(let message):
            return "Amazon API error: \(message)"
        case .decodingFailed(let detail):
            return "Failed to parse Amazon response: \(detail)"
        case .signingFailed:
            return "Failed to sign the Amazon API request."
        case .noResults:
            return "No products found for this search."
        }
    }
}

// MARK: - PA-API 5.0 Response Models

private struct PAAPISearchResponse: Codable {
    let SearchResult: PAAPISearchResult?
    let Errors: [PAAPIError]?
}

private struct PAAPISearchResult: Codable {
    let TotalResultCount: Int?
    let Items: [PAAPIItem]?
}

private struct PAAPIItem: Codable {
    let ASIN: String
    let DetailPageURL: String?
    let Images: PAAPIImages?
    let ItemInfo: PAAPIItemInfo?
    let Offers: PAAPIOffers?
}

private struct PAAPIImages: Codable {
    let Primary: PAAPIPrimaryImage?
}

private struct PAAPIPrimaryImage: Codable {
    let Large: PAAPIImageDetail?
    let Medium: PAAPIImageDetail?
}

private struct PAAPIImageDetail: Codable {
    let URL: String?
    let Height: Int?
    let Width: Int?
}

private struct PAAPIItemInfo: Codable {
    let Title: PAAPIDisplayValue?
}

private struct PAAPIDisplayValue: Codable {
    let DisplayValue: String?
}

private struct PAAPIOffers: Codable {
    let Listings: [PAAPIListing]?
}

private struct PAAPIListing: Codable {
    let Price: PAAPIPrice?
    let SavingBasis: PAAPIPrice?
    let DeliveryInfo: PAAPIDeliveryInfo?
}

private struct PAAPIPrice: Codable {
    let Amount: Double?
    let Currency: String?
    let DisplayAmount: String?
}

private struct PAAPIDeliveryInfo: Codable {
    let IsPrimeEligible: Bool?
    let IsFreeShippingEligible: Bool?
    let IsAmazonFulfilled: Bool?
}

private struct PAAPIError: Codable {
    let Code: String?
    let Message: String?
}

// MARK: - Amazon Service

class AmazonService {
    static let shared = AmazonService()

    private static let accessKeyKey = "com.cozify.amazon-access-key"
    private static let secretKeyKey = "com.cozify.amazon-secret-key"
    private static let partnerTagKey = "com.cozify.amazon-partner-tag"

    var accessKey: String {
        get { UserDefaults.standard.string(forKey: Self.accessKeyKey) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: Self.accessKeyKey) }
    }

    var secretKey: String {
        get { UserDefaults.standard.string(forKey: Self.secretKeyKey) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: Self.secretKeyKey) }
    }

    var partnerTag: String {
        get { UserDefaults.standard.string(forKey: Self.partnerTagKey) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: Self.partnerTagKey) }
    }

    var hasCredentials: Bool {
        !accessKey.isEmpty && !secretKey.isEmpty && !partnerTag.isEmpty
    }

    private let host = "webservices.amazon.com"
    private let region = "us-east-1"
    private let serviceName = "ProductAdvertisingAPI"
    private let searchPath = "/paapi5/searchitems"

    private init() {}

    // MARK: - Public API

    /// Searches PA-API 5.0 for the top product matching `query`.
    /// Returns `nil` silently when credentials aren't configured (fallback mode).
    func fetchProductDetails(for query: String) async throws -> AmazonProduct? {
        guard hasCredentials else { return nil }

        let requestBody = buildSearchRequestBody(keywords: query)

        guard let bodyData = try? JSONSerialization.data(withJSONObject: requestBody) else {
            throw AmazonServiceError.signingFailed
        }

        let now = Date()
        let amzTarget = "com.amazon.paapi5.v1.ProductAdvertisingAPIv1.SearchItems"

        let headers = try signRequest(
            method: "POST",
            path: searchPath,
            body: bodyData,
            amzTarget: amzTarget,
            date: now
        )

        guard let url = URL(string: "https://\(host)\(searchPath)") else {
            throw AmazonServiceError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = bodyData
        request.timeoutInterval = 15

        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            let errorBody = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw AmazonServiceError.apiError("HTTP \(http.statusCode): \(errorBody)")
        }

        let searchResponse: PAAPISearchResponse
        do {
            searchResponse = try JSONDecoder().decode(PAAPISearchResponse.self, from: data)
        } catch {
            throw AmazonServiceError.decodingFailed(error.localizedDescription)
        }

        if let errors = searchResponse.Errors, let first = errors.first {
            throw AmazonServiceError.apiError(first.Message ?? first.Code ?? "Unknown")
        }

        guard let item = searchResponse.SearchResult?.Items?.first else {
            throw AmazonServiceError.noResults
        }

        return mapToProduct(item)
    }

    /// Generates a plain Amazon search URL for use when PA-API credentials aren't set.
    func fallbackSearchURL(for query: String) -> URL? {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        var urlString = "https://www.amazon.com/s?k=\(encoded)"
        if !partnerTag.isEmpty {
            urlString += "&tag=\(partnerTag)"
        }
        return URL(string: urlString)
    }

    // MARK: - Request Building

    private func buildSearchRequestBody(keywords: String) -> [String: Any] {
        [
            "Keywords": keywords,
            "Resources": [
                "Images.Primary.Large",
                "Images.Primary.Medium",
                "ItemInfo.Title",
                "Offers.Listings.Price",
                "Offers.Listings.SavingBasis",
                "Offers.Listings.DeliveryInfo.IsPrimeEligible",
                "Offers.Listings.DeliveryInfo.IsFreeShippingEligible",
                "Offers.Listings.DeliveryInfo.IsAmazonFulfilled"
            ],
            "PartnerTag": partnerTag,
            "PartnerType": "Associates",
            "Marketplace": "www.amazon.com",
            "SearchIndex": "All",
            "ItemCount": 1
        ] as [String: Any]
    }

    private func mapToProduct(_ item: PAAPIItem) -> AmazonProduct {
        let listing = item.Offers?.Listings?.first
        let imageURL = item.Images?.Primary?.Large?.URL
            ?? item.Images?.Primary?.Medium?.URL

        return AmazonProduct(
            asin: item.ASIN,
            title: item.ItemInfo?.Title?.DisplayValue ?? "",
            productURL: item.DetailPageURL ?? "https://www.amazon.com/dp/\(item.ASIN)",
            imageURL: imageURL,
            currentPrice: listing?.Price?.DisplayAmount,
            listPrice: listing?.SavingBasis?.DisplayAmount,
            rating: nil,     // PA-API 5.0 doesn't expose review data
            reviewCount: nil,
            isPrime: listing?.DeliveryInfo?.IsPrimeEligible ?? false
        )
    }

    // MARK: - AWS Signature V4

    private func signRequest(
        method: String,
        path: String,
        body: Data,
        amzTarget: String,
        date: Date
    ) throws -> [String: String] {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")

        formatter.dateFormat = "yyyyMMdd'T'HHmmss'Z'"
        let amzDate = formatter.string(from: date)

        formatter.dateFormat = "yyyyMMdd"
        let dateStamp = formatter.string(from: date)

        let contentType = "application/json; charset=UTF-8"
        let contentEncoding = "amz-1.0"
        let signedHeaderNames = "content-encoding;content-type;host;x-amz-date;x-amz-target"

        // 1. Canonical request
        let payloadHash = sha256Hex(body)
        let canonicalHeaders = [
            "content-encoding:\(contentEncoding)",
            "content-type:\(contentType)",
            "host:\(host)",
            "x-amz-date:\(amzDate)",
            "x-amz-target:\(amzTarget)"
        ].joined(separator: "\n")

        let canonicalRequest = [
            method,
            path,
            "",
            canonicalHeaders,
            "",
            signedHeaderNames,
            payloadHash
        ].joined(separator: "\n")

        // 2. String to sign
        let credentialScope = "\(dateStamp)/\(region)/\(serviceName)/aws4_request"
        let stringToSign = [
            "AWS4-HMAC-SHA256",
            amzDate,
            credentialScope,
            sha256Hex(Data(canonicalRequest.utf8))
        ].joined(separator: "\n")

        // 3. Derive signing key
        let kDate    = hmacSHA256(key: Data("AWS4\(secretKey)".utf8), data: Data(dateStamp.utf8))
        let kRegion  = hmacSHA256(key: kDate,    data: Data(region.utf8))
        let kService = hmacSHA256(key: kRegion,  data: Data(serviceName.utf8))
        let kSigning = hmacSHA256(key: kService, data: Data("aws4_request".utf8))

        // 4. Signature
        let signature = hmacSHA256(key: kSigning, data: Data(stringToSign.utf8))
            .map { String(format: "%02x", $0) }
            .joined()

        // 5. Authorization header
        let authorization = "AWS4-HMAC-SHA256 Credential=\(accessKey)/\(credentialScope), SignedHeaders=\(signedHeaderNames), Signature=\(signature)"

        return [
            "Authorization": authorization,
            "Content-Encoding": contentEncoding,
            "Content-Type": contentType,
            "Host": host,
            "X-Amz-Date": amzDate,
            "X-Amz-Target": amzTarget
        ]
    }

    // MARK: - Crypto Helpers

    private func sha256Hex(_ data: Data) -> String {
        SHA256.hash(data: data)
            .map { String(format: "%02x", $0) }
            .joined()
    }

    private func hmacSHA256(key: Data, data: Data) -> Data {
        let symmetricKey = SymmetricKey(data: key)
        let mac = HMAC<SHA256>.authenticationCode(for: data, using: symmetricKey)
        return Data(mac)
    }
}
