import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @Namespace private var animation
    @AppStorage("com.cozify.hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        Group {
            if !hasCompletedOnboarding {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
            } else if horizontalSizeClass == .regular {
                SplitContentView()
                    .environmentObject(appState)
            } else {
                mainContent
            }
        }
    }

    private var mainContent: some View {
        ZStack {
            CozyBackground()

            switch appState.currentScreen {
            case .home:
                HomeView()
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.95)),
                        removal: .opacity.combined(with: .scale(scale: 1.05))
                    ))

            case .capture:
                CaptureView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity),
                        removal: .opacity
                    ))

            case .stylePicker(let image):
                StylePickerView(image: image)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .opacity
                    ))

            case .transforming(let image):
                TransformingView(image: image)
                    .transition(.opacity)

            case .results(let result):
                ResultsView(result: result)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.9)),
                        removal: .move(edge: .trailing)
                    ))
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.85), value: screenID)
    }

    private var screenID: String {
        switch appState.currentScreen {
        case .home: return "home"
        case .capture: return "capture"
        case .stylePicker: return "stylePicker"
        case .transforming: return "transforming"
        case .results: return "results"
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
}
