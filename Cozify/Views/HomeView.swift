import SwiftUI
import SwiftData

struct HomeView: View {
    @EnvironmentObject var appState: AppState

    @State private var flameScale: CGFloat = 1.0
    @State private var glowOpacity: Double = 0.5
    @State private var contentReady = false
    @State private var showHistory = false
    @State private var showSettings = false
    @State private var showWishlist = false
    @State private var showGallery = false

    @Query private var wishlistItems: [WishlistItem]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    heroSection
                    actionSection
                    if !appState.transformationHistory.isEmpty {
                        recentSection
                    }
                    howItWorksSection
                    Spacer(minLength: 50)
                }
            }
            .sheet(isPresented: $showHistory) {
                HistoryView()
                    .environmentObject(appState)
            }
            .sheet(isPresented: $showWishlist) {
                WishlistView()
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showGallery) {
                GalleryView()
            }
            .onAppear { startAnimations() }
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: 16) {
            // Settings button — top right
            HStack {
                Spacer()
                Button { showSettings = true } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 18))
                        .foregroundColor(CozyTheme.warmStone)
                        .padding(10)
                        .background(Circle().fill(Color.white.opacity(0.5)))
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            // Warm glowing flame icon
            ZStack {
                // Outer ambient glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [CozyTheme.honeyGold.opacity(0.4), CozyTheme.amberHearth.opacity(0.1), Color.clear],
                            center: .center,
                            startRadius: 5,
                            endRadius: 80
                        )
                    )
                    .frame(width: 160, height: 160)
                    .opacity(glowOpacity)

                // Inner warm circle
                Circle()
                    .fill(CozyTheme.honeyGold.opacity(0.2))
                    .frame(width: 90, height: 90)
                    .blur(radius: 6)

                Image(systemName: "flame.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                CozyTheme.amberHearth,
                                CozyTheme.honeyGold,
                                CozyTheme.firesideClay
                            ],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                    )
                    .shadow(color: CozyTheme.amberHearth.opacity(0.5), radius: 12, x: 0, y: 4)
                    .scaleEffect(flameScale)
            }

            VStack(spacing: 10) {
                Text("Cozify")
                    .font(CozyTheme.serifFont(size: 44, weight: .bold))
                    .foregroundColor(CozyTheme.espresso)
                    .shadow(color: CozyTheme.amberHearth.opacity(0.15), radius: 8, x: 0, y: 2)

                Text("make any space feel like home")
                    .font(CozyTheme.serifFont(size: 18))
                    .foregroundColor(CozyTheme.walnutBrown.opacity(0.8))
                    .italic()
            }
        }
        .opacity(contentReady ? 1 : 0)
        .offset(y: contentReady ? 0 : 20)
    }

    // MARK: - Action Buttons

    private var actionSection: some View {
        VStack(spacing: 14) {
            if !AIService.shared.hasAPIKey {
                apiKeyBanner
            }

            CozyButton(title: "Capture Your Space", icon: "camera.fill", style: .primary) {
                appState.currentScreen = .capture
            }

            if !appState.transformationHistory.isEmpty {
                CozyButton(title: "View History", icon: "book.closed.fill", style: .secondary) {
                    showHistory = true
                }
            }

            CozyButton(title: "Community Gallery", icon: "photo.on.rectangle.angled", style: .secondary) {
                showGallery = true
            }

            if !wishlistItems.isEmpty {
                CozyButton(title: "My List (\(wishlistItems.count))", icon: "heart.text.clipboard.fill", style: .secondary) {
                    showWishlist = true
                }
            }
        }
        .padding(.horizontal, 28)
        .padding(.top, 28)
        .opacity(contentReady ? 1 : 0)
        .offset(y: contentReady ? 0 : 25)
    }

    private var apiKeyBanner: some View {
        Button { showSettings = true } label: {
            HStack(spacing: 12) {
                Image(systemName: "key.fill")
                    .font(.system(size: 16))
                    .foregroundColor(CozyTheme.amberHearth)

                VStack(alignment: .leading, spacing: 2) {
                    Text("API Key Required")
                        .font(CozyTheme.serifFont(size: 14, weight: .semibold))
                        .foregroundColor(CozyTheme.espresso)
                    Text("Tap to add your OpenAI key")
                        .font(CozyTheme.bodyFont(size: 12))
                        .foregroundColor(CozyTheme.warmStone)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(CozyTheme.softClay)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(CozyTheme.honeyGold.opacity(0.12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(CozyTheme.amberHearth.opacity(0.2), lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - Recent Transformations

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .lastTextBaseline) {
                Text("Recent")
                    .font(CozyTheme.serifFont(size: 22, weight: .bold))
                    .foregroundColor(CozyTheme.espresso)
                Spacer()
                Button {
                    showHistory = true
                } label: {
                    Text("see all")
                        .font(CozyTheme.bodyFont(size: 14, weight: .semibold))
                        .foregroundColor(CozyTheme.amberHearth)
                }
            }
            .padding(.horizontal, 28)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(appState.transformationHistory.prefix(5)) { result in
                        recentCard(result)
                    }
                }
                .padding(.horizontal, 28)
            }
        }
        .padding(.top, 40)
    }

    private func recentCard(_ result: TransformationResult) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if let transformed = result.transformedImage {
                Image(uiImage: transformed)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 160, height: 120)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(CozyTheme.honeyGold.opacity(0.3), lineWidth: 1)
                    )
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(result.roomType)
                    .font(CozyTheme.serifFont(size: 15, weight: .semibold))
                    .foregroundColor(CozyTheme.espresso)
                Text("\(result.items.count) cozy items")
                    .font(CozyTheme.bodyFont(size: 12))
                    .foregroundColor(CozyTheme.warmStone)
            }
        }
        .onTapGesture {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                appState.currentScreen = .results(result)
            }
        }
    }

    // MARK: - How It Works

    private var howItWorksSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("How It Works")
                .font(CozyTheme.serifFont(size: 22, weight: .bold))
                .foregroundColor(CozyTheme.espresso)

            VStack(spacing: 14) {
                stepCard(
                    number: "1",
                    icon: "camera.fill",
                    title: "Snap a Photo",
                    detail: "Photograph any room you'd like to make cozier",
                    tint: CozyTheme.amberHearth
                )
                stepCard(
                    number: "2",
                    icon: "wand.and.stars",
                    title: "The Cozy Touch",
                    detail: "AI reimagines your space with warmth and texture",
                    tint: CozyTheme.firesideClay
                )
                stepCard(
                    number: "3",
                    icon: "bag.fill",
                    title: "Shop the Look",
                    detail: "Browse every item with links to bring it home",
                    tint: CozyTheme.walnutBrown
                )
            }
        }
        .padding(.horizontal, 28)
        .padding(.top, 40)
    }

    private func stepCard(number: String, icon: String, title: String, detail: String, tint: Color) -> some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(tint.opacity(0.1))
                    .frame(width: 52, height: 52)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(tint.opacity(0.15), lineWidth: 1)
                    )

                Image(systemName: icon)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(tint)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(CozyTheme.serifFont(size: 17, weight: .semibold))
                    .foregroundColor(CozyTheme.espresso)
                Text(detail)
                    .font(CozyTheme.bodyFont(size: 14))
                    .foregroundColor(CozyTheme.warmStone)
                    .lineSpacing(2)
            }

            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.65))
                .shadow(color: CozyTheme.walnutBrown.opacity(0.04), radius: 10, x: 0, y: 4)
                .shadow(color: tint.opacity(0.04), radius: 6, x: 0, y: 2)
        )
    }

    // MARK: - Animations

    private func startAnimations() {
        withAnimation(.easeOut(duration: 0.9)) {
            contentReady = true
        }

        withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
            flameScale = 1.06
        }

        withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
            glowOpacity = 0.8
        }
    }
}
