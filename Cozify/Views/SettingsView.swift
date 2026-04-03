import SwiftUI
import AuthenticationServices

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject private var authService = AuthService.shared
    @State private var apiKey: String = ""
    @State private var showKey = false
    @State private var saved = false
    @State private var affiliateTag: String = ""
    @State private var amazonAccessKey: String = ""
    @State private var amazonSecretKey: String = ""

    var body: some View {
        NavigationStack {
            ZStack {
                CozyBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {
                        // Account Section
                        accountSection

                        // Header
                        VStack(spacing: 8) {
                            Image(systemName: "key.fill")
                                .font(.system(size: 32))
                                .foregroundColor(CozyTheme.amberHearth)

                            Text("API Settings")
                                .font(CozyTheme.serifFont(size: 24, weight: .bold))
                                .foregroundColor(CozyTheme.espresso)

                            Text("enter your OpenAI API key to\nenable cozy transformations")
                                .font(CozyTheme.serifFont(size: 15))
                                .foregroundColor(CozyTheme.walnutBrown.opacity(0.7))
                                .italic()
                                .multilineTextAlignment(.center)
                                .lineSpacing(3)
                        }
                        .padding(.top, 20)

                        // API Key input
                        VStack(alignment: .leading, spacing: 10) {
                            Text("OpenAI API Key")
                                .font(CozyTheme.serifFont(size: 14, weight: .semibold))
                                .foregroundColor(CozyTheme.espresso)

                            HStack(spacing: 10) {
                                Group {
                                    if showKey {
                                        TextField("sk-...", text: $apiKey)
                                    } else {
                                        SecureField("sk-...", text: $apiKey)
                                    }
                                }
                                .font(CozyTheme.bodyFont(size: 15))
                                .autocorrectionDisabled()
                                .textInputAutocapitalization(.never)

                                Button {
                                    showKey.toggle()
                                } label: {
                                    Image(systemName: showKey ? "eye.slash" : "eye")
                                        .font(.system(size: 16))
                                        .foregroundColor(CozyTheme.warmStone)
                                }
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.white.opacity(0.8))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(CozyTheme.honeyGold.opacity(0.3), lineWidth: 1)
                                    )
                            )

                            Text("Your key is stored locally on this device and never shared.")
                                .font(CozyTheme.bodyFont(size: 12))
                                .foregroundColor(CozyTheme.warmStone)
                        }
                        .padding(.horizontal, 28)

                        // Save button
                        VStack(spacing: 12) {
                            CozyButton(title: saved ? "Saved!" : "Save Key", icon: saved ? "checkmark.circle.fill" : "square.and.arrow.down") {
                                AIService.shared.apiKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
                                withAnimation { saved = true }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                    withAnimation { saved = false }
                                }
                            }
                            .disabled(apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            .opacity(apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1)

                            if AIService.shared.hasAPIKey {
                                CozyButton(title: "Remove Key", icon: "trash", style: .subtle) {
                                    AIService.shared.apiKey = ""
                                    apiKey = ""
                                }
                            }
                        }
                        .padding(.horizontal, 28)

                        // Amazon / Affiliate Settings
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Amazon Settings")
                                .font(CozyTheme.serifFont(size: 18, weight: .bold))
                                .foregroundColor(CozyTheme.espresso)

                            Text("Optional: Add your Amazon Associates tag for affiliate links on all product URLs.")
                                .font(CozyTheme.bodyFont(size: 13))
                                .foregroundColor(CozyTheme.warmStone)
                                .lineSpacing(3)

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Affiliate Tag")
                                    .font(CozyTheme.bodyFont(size: 13, weight: .semibold))
                                    .foregroundColor(CozyTheme.espresso)
                                TextField("yourname-20", text: $affiliateTag)
                                    .font(CozyTheme.bodyFont(size: 15))
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                                    .padding(12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.white.opacity(0.8))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(CozyTheme.honeyGold.opacity(0.25), lineWidth: 1)
                                            )
                                    )
                                    .onChange(of: affiliateTag) { _, newValue in
                                        AmazonService.shared.partnerTag = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                                    }
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("PA-API Access Key")
                                    .font(CozyTheme.bodyFont(size: 13, weight: .semibold))
                                    .foregroundColor(CozyTheme.espresso)
                                SecureField("Access key", text: $amazonAccessKey)
                                    .font(CozyTheme.bodyFont(size: 15))
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                                    .padding(12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.white.opacity(0.8))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(CozyTheme.honeyGold.opacity(0.25), lineWidth: 1)
                                            )
                                    )
                                    .onChange(of: amazonAccessKey) { _, newValue in
                                        AmazonService.shared.accessKey = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                                    }
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("PA-API Secret Key")
                                    .font(CozyTheme.bodyFont(size: 13, weight: .semibold))
                                    .foregroundColor(CozyTheme.espresso)
                                SecureField("Secret key", text: $amazonSecretKey)
                                    .font(CozyTheme.bodyFont(size: 15))
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                                    .padding(12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.white.opacity(0.8))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(CozyTheme.honeyGold.opacity(0.25), lineWidth: 1)
                                            )
                                    )
                                    .onChange(of: amazonSecretKey) { _, newValue in
                                        AmazonService.shared.secretKey = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                                    }
                            }
                        }
                        .padding(.horizontal, 28)
                        .padding(.top, 8)

                        // Instructions
                        VStack(alignment: .leading, spacing: 14) {
                            Text("How to get a key")
                                .font(CozyTheme.serifFont(size: 18, weight: .bold))
                                .foregroundColor(CozyTheme.espresso)

                            instructionRow(step: "1", text: "Go to platform.openai.com")
                            instructionRow(step: "2", text: "Sign in or create an account")
                            instructionRow(step: "3", text: "Navigate to API Keys in settings")
                            instructionRow(step: "4", text: "Create a new secret key and paste it above")

                            Text("Cozify uses GPT-4o for room analysis and GPT Image for transformation. Standard OpenAI API rates apply.")
                                .font(CozyTheme.bodyFont(size: 13))
                                .foregroundColor(CozyTheme.warmStone)
                                .lineSpacing(3)
                                .padding(.top, 4)
                        }
                        .padding(.horizontal, 28)
                        .padding(.top, 8)
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(CozyTheme.serifFont(size: 16, weight: .semibold))
                        .foregroundColor(CozyTheme.amberHearth)
                }
            }
            .onAppear {
                apiKey = AIService.shared.apiKey
                affiliateTag = AmazonService.shared.partnerTag
                amazonAccessKey = AmazonService.shared.accessKey
                amazonSecretKey = AmazonService.shared.secretKey
            }
        }
    }

    // MARK: - Account Section

    @ViewBuilder
    private var accountSection: some View {
        VStack(spacing: 14) {
            if authService.isSignedIn {
                VStack(spacing: 12) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(CozyTheme.amberHearth)

                    if let name = authService.displayName, !name.isEmpty {
                        Text(name)
                            .font(CozyTheme.serifFont(size: 20, weight: .bold))
                            .foregroundColor(CozyTheme.espresso)
                    }

                    Text("Signed in with Apple")
                        .font(CozyTheme.bodyFont(size: 14))
                        .foregroundColor(CozyTheme.warmStone)

                    CozyButton(title: "Sign Out", icon: "rectangle.portrait.and.arrow.right", style: .subtle) {
                        authService.signOut()
                    }
                }
                .padding(.horizontal, 28)
            } else {
                VStack(spacing: 10) {
                    Image(systemName: "person.crop.circle.badge.plus")
                        .font(.system(size: 32))
                        .foregroundColor(CozyTheme.amberHearth)

                    Text("Sign in for Cloud Sync")
                        .font(CozyTheme.serifFont(size: 18, weight: .bold))
                        .foregroundColor(CozyTheme.espresso)

                    Text("sign in to sync your transformations across devices")
                        .font(CozyTheme.bodyFont(size: 13))
                        .foregroundColor(CozyTheme.warmStone)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)

                    SignInWithAppleButtonView(style: .black)
                        .frame(height: 50)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                }
                .padding(.horizontal, 28)
            }
        }
        .padding(.top, 20)
        .padding(.bottom, 4)
    }

    private func instructionRow(step: String, text: String) -> some View {
        HStack(spacing: 12) {
            Text(step)
                .font(CozyTheme.serifFont(size: 14, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 26, height: 26)
                .background(Circle().fill(CozyTheme.amberHearth))

            Text(text)
                .font(CozyTheme.bodyFont(size: 15))
                .foregroundColor(CozyTheme.espresso.opacity(0.85))
        }
    }
}
