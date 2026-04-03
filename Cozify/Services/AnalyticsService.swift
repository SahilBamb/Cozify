import Foundation

// MARK: - Analytics Protocol

protocol AnalyticsProvider {
    func track(event: AnalyticsEvent, properties: [String: String])
    func identify(userID: String)
    func reset()
}

// MARK: - Analytics Events

enum AnalyticsEvent: String {
    case transformationStarted = "transformation_started"
    case transformationCompleted = "transformation_completed"
    case styleSelected = "style_selected"
    case itemClicked = "item_clicked"
    case shareAction = "share_action"
    case subscriptionViewed = "subscription_viewed"
    case subscriptionPurchased = "subscription_purchased"
    case onboardingCompleted = "onboarding_completed"
    case appLaunched = "app_launched"
}

// MARK: - Analytics Service

final class AnalyticsService {
    static let shared = AnalyticsService()

    private static let optInKey = "com.cozify.analytics-opt-in"

    var isOptedIn: Bool {
        get { UserDefaults.standard.bool(forKey: Self.optInKey) }
        set { UserDefaults.standard.set(newValue, forKey: Self.optInKey) }
    }

    private var providers: [AnalyticsProvider] = []

    private init() {
        providers.append(TelemetryDeckProvider())
    }

    func addProvider(_ provider: AnalyticsProvider) {
        providers.append(provider)
    }

    // MARK: - Tracking

    func track(event: AnalyticsEvent, properties: [String: String] = [:]) {
        guard isOptedIn else { return }
        for provider in providers {
            provider.track(event: event, properties: properties)
        }
    }

    func identify(userID: String) {
        guard isOptedIn else { return }
        for provider in providers {
            provider.identify(userID: userID)
        }
    }

    func reset() {
        for provider in providers {
            provider.reset()
        }
    }
}

// MARK: - TelemetryDeck-Compatible Provider

/// Lightweight implementation that formats events for TelemetryDeck's signal API.
/// Replace the appID and enable network calls for production use.
final class TelemetryDeckProvider: AnalyticsProvider {
    private let appID: String
    private let endpoint = "https://nom.telemetrydeck.com/v1/"
    private var currentUserID: String?

    init(appID: String = "YOUR_TELEMETRYDECK_APP_ID") {
        self.appID = appID
    }

    func track(event: AnalyticsEvent, properties: [String: String]) {
        var payload: [String: Any] = [
            "appID": appID,
            "type": event.rawValue,
            "clientUser": currentUserID ?? anonymousID,
            "payload": properties
        ]
        payload["sessionID"] = sessionID

        #if DEBUG
        print("[Analytics] \(event.rawValue) \(properties)")
        #else
        sendSignal(payload)
        #endif
    }

    func identify(userID: String) {
        currentUserID = userID.sha256Hash
    }

    func reset() {
        currentUserID = nil
    }

    // MARK: - Helpers

    private var anonymousID: String {
        let key = "com.cozify.analytics-anonymous-id"
        if let existing = UserDefaults.standard.string(forKey: key) {
            return existing
        }
        let newID = UUID().uuidString
        UserDefaults.standard.set(newID, forKey: key)
        return newID
    }

    private var sessionID: String {
        UUID().uuidString
    }

    private func sendSignal(_ payload: [String: Any]) {
        guard let url = URL(string: endpoint),
              let body = try? JSONSerialization.data(withJSONObject: [payload]) else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = body

        URLSession.shared.dataTask(with: request).resume()
    }
}

// MARK: - Simple SHA-256 hashing for user privacy

import CryptoKit

private extension String {
    var sha256Hash: String {
        let data = Data(self.utf8)
        let hash = SHA256.hash(data: data)
        return hash.map { String(format: "%02x", $0) }.joined()
    }
}
