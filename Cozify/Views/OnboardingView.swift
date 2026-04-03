import SwiftUI

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool

    @State private var apiKeyDraft = ""
    @FocusState private var apiKeyFocused: Bool

    var body: some View {
        ZStack {
            CozyTheme.backgroundGradient
                .ignoresSafeArea()

            GeometryReader { geo in
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [CozyTheme.honeyGold.opacity(0.4), Color.clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 200
                        )
                    )
                    .frame(width: 380, height: 380)
                    .offset(x: -100, y: -80)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [CozyTheme.amberHearth.opacity(0.15), Color.clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 180
                        )
                    )
                    .frame(width: 340, height: 340)
                    .offset(x: geo.size.width - 80, y: geo.size.height * 0.35)
            }
            .ignoresSafeArea()

            TabView {
                welcomePage
                howItWorksPage
                getStartedPage
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
        }
    }

    // MARK: - Page 1

    private var welcomePage: some View {
        VStack(spacing: 28) {
            Spacer(minLength: 40)

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                CozyTheme.honeyGold.opacity(0.45),
                                CozyTheme.amberHearth.opacity(0.15),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 5,
                            endRadius: 88
                        )
                    )
                    .frame(width: 170, height: 170)

                Image(systemName: "flame.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [CozyTheme.amberHearth, CozyTheme.burntAmber],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: CozyTheme.honeyGold.opacity(0.6), radius: 12, x: 0, y: 4)
            }

            Text("Welcome to Cozify")
                .font(CozyTheme.serifFont(size: 32, weight: .bold))
                .foregroundColor(CozyTheme.espresso)
                .multilineTextAlignment(.center)

            Text("Transform any space into a cozy retreat")
                .font(CozyTheme.bodyFont(size: 18, weight: .medium))
                .foregroundColor(CozyTheme.walnutBrown)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)

            Spacer()
            swipeHint
        }
        .padding(.bottom, 32)
    }

    // MARK: - Page 2

    private var howItWorksPage: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 36)

            Text("How it works")
                .font(CozyTheme.serifFont(size: 30, weight: .bold))
                .foregroundColor(CozyTheme.espresso)

            VStack(spacing: 22) {
                howItRow(
                    icon: "camera.fill",
                    title: "Snap your space",
                    detail: "Capture or choose a photo of any room you want to cozy up."
                )
                howItRow(
                    icon: "sparkles",
                    title: "AI reimagines it",
                    detail: "Our model suggests a warm makeover and a curated shopping list."
                )
                howItRow(
                    icon: "cart.fill",
                    title: "Shop the look",
                    detail: "Browse items with estimates and links to bring the vibe home."
                )
            }
            .padding(.horizontal, 28)

            Spacer()
            swipeHint
        }
        .padding(.bottom, 32)
    }

    private func howItRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill(CozyTheme.honeyGold.opacity(0.35))
                    .frame(width: 52, height: 52)
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(CozyTheme.amberHearth)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(CozyTheme.serifFont(size: 18, weight: .bold))
                    .foregroundColor(CozyTheme.espresso)
                Text(detail)
                    .font(CozyTheme.bodyFont(size: 15, weight: .regular))
                    .foregroundColor(CozyTheme.warmStone)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Page 3

    private var getStartedPage: some View {
        VStack(spacing: 22) {
            Spacer(minLength: 32)

            Text("Get started")
                .font(CozyTheme.serifFont(size: 30, weight: .bold))
                .foregroundColor(CozyTheme.espresso)

            Text("Add your OpenAI API key to enable transformations, or skip and add it later in Settings.")
                .font(CozyTheme.bodyFont(size: 16, weight: .regular))
                .foregroundColor(CozyTheme.walnutBrown)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)

            VStack(alignment: .leading, spacing: 8) {
                Text("API key")
                    .font(CozyTheme.bodyFont(size: 14, weight: .semibold))
                    .foregroundColor(CozyTheme.walnutBrown)

                SecureField("sk-...", text: $apiKeyDraft)
                    .textContentType(.password)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .font(CozyTheme.bodyFont(size: 16, weight: .regular))
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.white.opacity(0.85))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(CozyTheme.amberHearth.opacity(0.35), lineWidth: 1)
                            )
                    )
                    .focused($apiKeyFocused)
            }
            .padding(.horizontal, 28)

            VStack(spacing: 12) {
                Button {
                    let trimmed = apiKeyDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmed.isEmpty {
                        AIService.shared.apiKey = trimmed
                    }
                    finishOnboarding()
                } label: {
                    Text("Continue")
                        .font(CozyTheme.bodyFont(size: 17, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(CozyTheme.amberGradient)
                        )
                        .foregroundColor(.white)
                        .shadow(color: CozyTheme.amberHearth.opacity(0.35), radius: 10, x: 0, y: 4)
                }
                .padding(.horizontal, 28)

                Button {
                    finishOnboarding()
                } label: {
                    Text("Skip for now")
                        .font(CozyTheme.bodyFont(size: 16, weight: .medium))
                        .foregroundColor(CozyTheme.warmStone)
                }
            }

            Spacer()
        }
        .padding(.bottom, 40)
        .onAppear {
            apiKeyDraft = AIService.shared.apiKey
        }
    }

    private var swipeHint: some View {
        Text("Swipe for more")
            .font(CozyTheme.serifFont(size: 14))
            .foregroundColor(CozyTheme.warmStone)
            .italic()
    }

    private func finishOnboarding() {
        apiKeyFocused = false
        hasCompletedOnboarding = true
    }
}

#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
}
