import SwiftUI

// MARK: - Gallery View

struct GalleryView: View {
    @StateObject private var favorites = FavoritesManager.shared
    @State private var entries: [GalleryEntry] = []
    @State private var selectedRoomFilter: String?
    @State private var selectedStyleFilter: String?
    @State private var sortByPopular = false
    @Environment(\.dismiss) private var dismiss

    private var roomTypes: [String] {
        Array(Set(entries.map(\.roomType))).sorted()
    }

    private var styleNames: [String] {
        Array(Set(entries.map(\.styleName))).sorted()
    }

    private var filteredEntries: [GalleryEntry] {
        var result = entries.map { entry in
            var copy = entry
            copy.isFavorited = favorites.isFavorited(entry.id)
            return copy
        }

        if let room = selectedRoomFilter {
            result = result.filter { $0.roomType == room }
        }
        if let style = selectedStyleFilter {
            result = result.filter { $0.styleName == style }
        }
        if sortByPopular {
            result.sort { $0.favoriteCount > $1.favoriteCount }
        }
        return result
    }

    var body: some View {
        NavigationStack {
            ZStack {
                CozyBackground()

                if entries.isEmpty {
                    emptyState
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            filterBar
                            sortToggle
                            masonryGrid
                        }
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Community Gallery")
                        .font(CozyTheme.serifFont(size: 20, weight: .bold))
                        .foregroundColor(CozyTheme.espresso)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(CozyTheme.warmStone)
                    }
                }
            }
        }
        .onAppear { loadMockData() }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 56, weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [CozyTheme.honeyGold, CozyTheme.amberHearth],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            VStack(spacing: 8) {
                Text("No Cozy Spaces Yet")
                    .font(CozyTheme.serifFont(size: 24, weight: .bold))
                    .foregroundColor(CozyTheme.espresso)

                Text("Be the first to share your transformation\nand inspire others to get cozy.")
                    .font(CozyTheme.bodyFont(size: 15))
                    .foregroundColor(CozyTheme.warmStone)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
        }
        .padding(40)
    }

    // MARK: - Filter Bar

    private var filterBar: some View {
        VStack(spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    chipButton(label: "All Rooms", isSelected: selectedRoomFilter == nil) {
                        selectedRoomFilter = nil
                    }
                    ForEach(roomTypes, id: \.self) { room in
                        chipButton(label: room, isSelected: selectedRoomFilter == room) {
                            selectedRoomFilter = (selectedRoomFilter == room) ? nil : room
                        }
                    }
                }
                .padding(.horizontal, 20)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    chipButton(label: "All Styles", isSelected: selectedStyleFilter == nil) {
                        selectedStyleFilter = nil
                    }
                    ForEach(styleNames, id: \.self) { style in
                        chipButton(label: style, isSelected: selectedStyleFilter == style) {
                            selectedStyleFilter = (selectedStyleFilter == style) ? nil : style
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .padding(.top, 8)
    }

    private func chipButton(label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(CozyTheme.bodyFont(size: 13, weight: .semibold))
                .foregroundColor(isSelected ? .white : CozyTheme.espresso)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected
                              ? AnyShapeStyle(CozyTheme.amberGradient)
                              : AnyShapeStyle(Color.white.opacity(0.75)))
                        .shadow(
                            color: isSelected ? CozyTheme.amberHearth.opacity(0.3) : Color.clear,
                            radius: 6, x: 0, y: 3
                        )
                )
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: - Sort Toggle

    private var sortToggle: some View {
        HStack {
            Spacer()
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    sortByPopular.toggle()
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: sortByPopular ? "flame.fill" : "clock")
                        .font(.system(size: 13))
                    Text(sortByPopular ? "Most Cozified" : "Recent")
                        .font(CozyTheme.bodyFont(size: 13, weight: .semibold))
                }
                .foregroundColor(CozyTheme.espresso)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(Color.white.opacity(0.75))
                        .shadow(color: CozyTheme.walnutBrown.opacity(0.06), radius: 6, x: 0, y: 3)
                )
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Masonry Grid

    private var masonryGrid: some View {
        let left = filteredEntries.enumerated().filter { $0.offset % 2 == 0 }.map(\.element)
        let right = filteredEntries.enumerated().filter { $0.offset % 2 == 1 }.map(\.element)

        return HStack(alignment: .top, spacing: 12) {
            LazyVStack(spacing: 12) {
                ForEach(left) { entry in
                    galleryCard(entry: entry)
                }
            }
            LazyVStack(spacing: 12) {
                ForEach(right) { entry in
                    galleryCard(entry: entry)
                }
            }
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Gallery Card

    private func galleryCard(entry: GalleryEntry) -> some View {
        let isFav = favorites.isFavorited(entry.id)
        let height: CGFloat = cardHeight(for: entry)

        return VStack(alignment: .leading, spacing: 0) {
            if let image = entry.localImage {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: height)
                    .clipped()
            } else {
                ZStack {
                    CozyTheme.linenWhite
                    Image(systemName: "photo")
                        .font(.system(size: 28))
                        .foregroundColor(CozyTheme.warmStone.opacity(0.5))
                }
                .frame(height: height)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(entry.roomType)
                        .font(CozyTheme.bodyFont(size: 11, weight: .semibold))
                        .foregroundColor(CozyTheme.amberHearth)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(
                            Capsule()
                                .fill(CozyTheme.honeyGold.opacity(0.15))
                        )

                    Text(entry.styleName)
                        .font(CozyTheme.bodyFont(size: 11, weight: .semibold))
                        .foregroundColor(CozyTheme.firesideClay)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(
                            Capsule()
                                .fill(CozyTheme.firesideClay.opacity(0.12))
                        )
                }

                HStack {
                    Text("by \(entry.authorName)")
                        .font(CozyTheme.bodyFont(size: 12))
                        .foregroundColor(CozyTheme.warmStone)

                    Spacer()

                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            favorites.toggle(entry.id)
                            toggleFavoriteCount(entryID: entry.id, nowFavorited: !isFav)
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: isFav ? "heart.fill" : "heart")
                                .font(.system(size: 14))
                                .foregroundColor(isFav ? CozyTheme.firesideClay : CozyTheme.warmStone)
                            Text("\(effectiveFavoriteCount(entry: entry, isFav: isFav))")
                                .font(CozyTheme.bodyFont(size: 12, weight: .medium))
                                .foregroundColor(isFav ? CozyTheme.firesideClay : CozyTheme.warmStone)
                        }
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
            }
            .padding(12)
        }
        .background(Color.white.opacity(0.85))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: CozyTheme.walnutBrown.opacity(0.06), radius: 12, x: 0, y: 6)
        .shadow(color: CozyTheme.amberHearth.opacity(0.04), radius: 6, x: 0, y: 2)
    }

    private func cardHeight(for entry: GalleryEntry) -> CGFloat {
        let hash = abs(entry.id.hashValue)
        let heights: [CGFloat] = [160, 190, 220, 200, 170]
        return heights[hash % heights.count]
    }

    private func effectiveFavoriteCount(entry: GalleryEntry, isFav: Bool) -> Int {
        let base = entry.favoriteCount
        if isFav && !entry.isFavorited { return base + 1 }
        if !isFav && entry.isFavorited { return max(base - 1, 0) }
        return base
    }

    private func toggleFavoriteCount(entryID: String, nowFavorited: Bool) {
        guard let idx = entries.firstIndex(where: { $0.id == entryID }) else { return }
        if nowFavorited {
            entries[idx].favoriteCount += 1
            entries[idx].isFavorited = true
        } else {
            entries[idx].favoriteCount = max(entries[idx].favoriteCount - 1, 0)
            entries[idx].isFavorited = false
        }
    }

    // MARK: - Mock Data

    private func loadMockData() {
        guard entries.isEmpty else { return }

        let rooms = ["Living Room", "Bedroom", "Reading Nook", "Kitchen", "Bathroom", "Office"]
        let styles = CozyStyle.allStyles.map(\.name)
        let authors = ["Emma S.", "Liam K.", "Aria N.", "Noah B.", "Mia C.", "James W.", "Zoe P.", "Owen H."]

        entries = (0..<12).map { i in
            let id = "mock-\(i)"
            return GalleryEntry(
                id: id,
                imageURL: nil,
                localImage: nil,
                roomType: rooms[i % rooms.count],
                styleName: styles[i % styles.count],
                authorName: authors[i % authors.count],
                date: Date().addingTimeInterval(Double(-i * 86400)),
                favoriteCount: [24, 67, 12, 91, 45, 8, 33, 56, 19, 73, 5, 41][i],
                isFavorited: favorites.isFavorited(id)
            )
        }
    }
}
