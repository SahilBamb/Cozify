import Foundation

final class FavoritesManager: ObservableObject {
    static let shared = FavoritesManager()

    private let key = "cozify_favorited_entry_ids"

    @Published private(set) var favoritedIDs: Set<String>

    private init() {
        let stored = UserDefaults.standard.stringArray(forKey: key) ?? []
        favoritedIDs = Set(stored)
    }

    func isFavorited(_ id: String) -> Bool {
        favoritedIDs.contains(id)
    }

    func toggle(_ id: String) {
        if favoritedIDs.contains(id) {
            favoritedIDs.remove(id)
        } else {
            favoritedIDs.insert(id)
        }
        persist()
    }

    private func persist() {
        UserDefaults.standard.set(Array(favoritedIDs), forKey: key)
    }
}
