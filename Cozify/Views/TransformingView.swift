import SwiftUI

struct TransformingView: View {
    @EnvironmentObject var appState: AppState
    let image: UIImage

    @State private var progress: CGFloat = 0
    @State private var currentPhrase = 0
    @State private var phraseOpacity: Double = 1
    @State private var flameScale: CGFloat = 1.0
    @State private var ringRotation: Double = 0
    @State private var errorMessage: String?

    private let phrases = [
        "warming up the space...",
        "studying the room...",
        "adding soft lighting...",
        "layering cozy textures...",
        "placing a few candles...",
        "draping a throw blanket...",
        "picking out the perfect items...",
        "generating your cozy space...",
        "almost home..."
    ]

    var body: some View {
        VStack(spacing: 36) {
            Spacer()

            // Cozy animated loader
            ZStack {
                // Outer rotating ring of warmth
                Circle()
                    .stroke(
                        AngularGradient(
                            colors: [
                                CozyTheme.honeyGold.opacity(0.4),
                                CozyTheme.amberHearth.opacity(0.6),
                                CozyTheme.firesideClay.opacity(0.3),
                                CozyTheme.honeyGold.opacity(0.1),
                                CozyTheme.honeyGold.opacity(0.4)
                            ],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 3, lineCap: .round)
                    )
                    .frame(width: 140, height: 140)
                    .rotationEffect(.degrees(ringRotation))

                // Pulsing glow layers
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    CozyTheme.honeyGold.opacity(0.15 - Double(i) * 0.04),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 5,
                                endRadius: CGFloat(70 + i * 25)
                            )
                        )
                        .frame(width: CGFloat(140 + i * 50), height: CGFloat(140 + i * 50))
                        .scaleEffect(flameScale + CGFloat(i) * 0.02)
                }

                // Flame icon
                Image(systemName: "flame.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [CozyTheme.amberHearth, CozyTheme.honeyGold, CozyTheme.firesideClay],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                    )
                    .shadow(color: CozyTheme.amberHearth.opacity(0.6), radius: 16, x: 0, y: 4)
                    .scaleEffect(flameScale)
            }

            // Text
            VStack(spacing: 10) {
                Text("Making It Cozy")
                    .font(CozyTheme.serifFont(size: 28, weight: .bold))
                    .foregroundColor(CozyTheme.espresso)

                Text(phrases[currentPhrase])
                    .font(CozyTheme.serifFont(size: 16))
                    .foregroundColor(CozyTheme.walnutBrown.opacity(0.7))
                    .italic()
                    .opacity(phraseOpacity)
                    .animation(.easeInOut(duration: 0.4), value: phraseOpacity)
            }

            // Progress bar
            VStack(spacing: 10) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(CozyTheme.softClay.opacity(0.25))
                            .frame(height: 6)

                        Capsule()
                            .fill(CozyTheme.amberGradient)
                            .frame(width: geo.size.width * progress, height: 6)
                            .shadow(color: CozyTheme.amberHearth.opacity(0.4), radius: 4, x: 0, y: 0)
                    }
                }
                .frame(height: 6)

                Text("\(Int(progress * 100))%")
                    .font(CozyTheme.bodyFont(size: 13, weight: .medium))
                    .foregroundColor(CozyTheme.warmStone)
            }
            .padding(.horizontal, 64)

            if let error = errorMessage {
                // Error state
                VStack(spacing: 14) {
                    Text("Couldn't finish cozying up")
                        .font(CozyTheme.serifFont(size: 18, weight: .semibold))
                        .foregroundColor(CozyTheme.espresso)
                        .multilineTextAlignment(.center)

                    Text(error)
                        .font(CozyTheme.bodyFont(size: 15, weight: .regular))
                        .foregroundColor(CozyTheme.walnutBrown)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)

                    CozyButton(title: "Try Again", icon: "arrow.clockwise", style: .secondary) {
                        errorMessage = nil
                        startTransformation()
                    }
                    .padding(.horizontal, 60)

                    CozyButton(title: "Go Back", icon: "chevron.left", style: .subtle) {
                        appState.currentScreen = .home
                    }
                    .padding(.horizontal, 60)
                }
                .transition(.opacity)
            } else {
                // Original photo thumbnail
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 110, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(CozyTheme.honeyGold.opacity(0.4), lineWidth: 2)
                    )
                    .shadow(color: CozyTheme.walnutBrown.opacity(0.15), radius: 12, x: 0, y: 6)
                    .opacity(0.85)
            }

            Spacer()
        }
        .onAppear { startTransformation() }
    }

    private func startTransformation() {
        progress = 0.01
        currentPhrase = 0
        errorMessage = nil

        // Slow progress that pauses at 90% until the API finishes
        withAnimation(.easeOut(duration: 15.0)) {
            progress = 0.9
        }

        // Flame breathing
        withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
            flameScale = 1.08
        }

        // Ring rotation
        withAnimation(.linear(duration: 6.0).repeatForever(autoreverses: false)) {
            ringRotation = 360
        }

        // Cycle through phrases at a slower pace for real API calls
        Timer.scheduledTimer(withTimeInterval: 2.5, repeats: true) { timer in
            if currentPhrase >= phrases.count - 1 || errorMessage != nil {
                timer.invalidate()
                return
            }
            phraseOpacity = 0
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                currentPhrase += 1
                phraseOpacity = 1
            }
        }

        // Trigger AI service
        Task {
            do {
                let extras = Array(appState.capturedImages.dropFirst())
                let result = try await AIService.shared.transformSpace(
                    image: image,
                    additionalImages: extras,
                    style: appState.selectedStyle,
                    intensity: appState.selectedIntensity,
                    budget: appState.budgetAmount
                )
                await MainActor.run {
                    // Complete the progress bar
                    withAnimation(.easeInOut(duration: 0.5)) {
                        progress = 1.0
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                        appState.addResult(result)
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                            appState.currentScreen = .results(result)
                        }
                    }
                }
            } catch {
                await MainActor.run {
                    withAnimation {
                        errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }
}
