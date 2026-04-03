import SwiftUI
import SwiftData

@main
struct CozifyApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .onAppear {
                    if let container = try? ModelContainer(for: TransformationRecord.self, WishlistItem.self, CozifyProject.self) {
                        appState.configure(with: container.mainContext)
                    }
                }
        }
        .modelContainer(for: [TransformationRecord.self, WishlistItem.self, CozifyProject.self])
    }
}
