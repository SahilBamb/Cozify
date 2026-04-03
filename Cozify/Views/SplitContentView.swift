import SwiftUI

// MARK: - iPad Sidebar Navigation

enum SidebarDestination: String, CaseIterable, Identifiable {
    case home = "Home"
    case capture = "Capture"
    case history = "History"
    case wishlist = "Wishlist"
    case gallery = "Gallery"
    case settings = "Settings"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .capture: return "camera.fill"
        case .history: return "clock.fill"
        case .wishlist: return "heart.fill"
        case .gallery: return "photo.on.rectangle.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

struct SplitContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedDestination: SidebarDestination? = .home
    @State private var columnVisibility: NavigationSplitViewVisibility = .doubleColumn

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            sidebar
        } detail: {
            detailView
        }
        .navigationSplitViewStyle(.balanced)
    }

    // MARK: - Sidebar

    private var sidebar: some View {
        List(SidebarDestination.allCases, selection: $selectedDestination) { destination in
            Label {
                Text(destination.rawValue)
                    .font(CozyTheme.serifFont(size: 17))
                    .foregroundColor(CozyTheme.espresso)
            } icon: {
                Image(systemName: destination.icon)
                    .foregroundColor(CozyTheme.amberHearth)
            }
            .tag(destination)
            .listRowBackground(
                selectedDestination == destination
                    ? CozyTheme.honeyGold.opacity(0.15)
                    : Color.clear
            )
        }
        .listStyle(.sidebar)
        .scrollContentBackground(.hidden)
        .background(CozyTheme.candlelitCream)
        .navigationTitle("Cozify")
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Cozify")
                    .font(CozyTheme.serifFont(size: 22, weight: .bold))
                    .foregroundColor(CozyTheme.espresso)
            }
        }
    }

    // MARK: - Detail View

    @ViewBuilder
    private var detailView: some View {
        ZStack {
            CozyBackground()

            switch selectedDestination {
            case .home, .none:
                HomeView()
            case .capture:
                CaptureView()
            case .history:
                HistoryView()
            case .wishlist:
                WishlistView()
            case .gallery:
                GalleryView()
            case .settings:
                SettingsView()
            }
        }
    }
}

#Preview {
    SplitContentView()
        .environmentObject(AppState())
}
