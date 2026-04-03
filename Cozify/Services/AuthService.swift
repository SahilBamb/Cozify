import SwiftUI
import AuthenticationServices

// MARK: - AuthService

@MainActor
final class AuthService: NSObject, ObservableObject {
    static let shared = AuthService()

    private enum Keys {
        static let userID = "com.cozify.user-id"
        static let displayName = "com.cozify.display-name"
    }

    @Published var isSignedIn: Bool = false
    @Published var userID: String?
    @Published var displayName: String?

    private override init() {
        super.init()
        restoreCredentials()
    }

    // MARK: - Credential Persistence

    private func restoreCredentials() {
        let storedID = UserDefaults.standard.string(forKey: Keys.userID)
        let storedName = UserDefaults.standard.string(forKey: Keys.displayName)
        if let storedID, !storedID.isEmpty {
            userID = storedID
            displayName = storedName
            isSignedIn = true
        }
    }

    private func persistCredentials(userID: String, displayName: String?) {
        UserDefaults.standard.set(userID, forKey: Keys.userID)
        UserDefaults.standard.set(displayName, forKey: Keys.displayName)
        self.userID = userID
        self.displayName = displayName
        self.isSignedIn = true
    }

    private func clearCredentials() {
        UserDefaults.standard.removeObject(forKey: Keys.userID)
        UserDefaults.standard.removeObject(forKey: Keys.displayName)
        userID = nil
        displayName = nil
        isSignedIn = false
    }

    // MARK: - Sign In / Out

    func signIn() {
        let provider = ASAuthorizationAppleIDProvider()
        let request = provider.createRequest()
        request.requestedScopes = [.fullName, .email]

        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.performRequests()
    }

    func signOut() {
        clearCredentials()
    }
}

// MARK: - ASAuthorizationControllerDelegate

extension AuthService: ASAuthorizationControllerDelegate {
    nonisolated func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else { return }

        let uid = credential.user
        let givenName = credential.fullName?.givenName
        let familyName = credential.fullName?.familyName
        let name: String? = [givenName, familyName]
            .compactMap { $0 }
            .joined(separator: " ")
            .nilIfEmpty

        Task { @MainActor in
            persistCredentials(userID: uid, displayName: name ?? displayName)
        }
    }

    nonisolated func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        // User cancelled or auth failed — no action needed for local-first UX
    }
}

// MARK: - SwiftUI Sign-In Button Wrapper

struct SignInWithAppleButtonView: UIViewRepresentable {
    var style: ASAuthorizationAppleIDButton.Style

    func makeUIView(context: Context) -> ASAuthorizationAppleIDButton {
        let button = ASAuthorizationAppleIDButton(
            authorizationButtonType: .signIn,
            authorizationButtonStyle: style
        )
        button.addTarget(context.coordinator, action: #selector(Coordinator.tapped), for: .touchUpInside)
        button.cornerRadius = 18
        return button
    }

    func updateUIView(_ uiView: ASAuthorizationAppleIDButton, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject {
        @objc func tapped() {
            Task { @MainActor in
                AuthService.shared.signIn()
            }
        }
    }
}

// MARK: - Helpers

private extension String {
    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}
