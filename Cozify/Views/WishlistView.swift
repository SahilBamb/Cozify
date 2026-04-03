import SwiftUI
import SwiftData

struct WishlistView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WishlistItem.dateAdded, order: .reverse) private var items: [WishlistItem]

    @State private var showShareSheet = false
    @State private var shareText = ""

    private var totalEstimatedCost: Double {
        items.reduce(0) { $0 + $1.priceMidpoint }
    }

    private var groupedItems: [(category: ItemCategory, items: [WishlistItem])] {
        let grouped = Dictionary(grouping: items) { $0.category }
        return ItemCategory.allCases
            .filter { grouped[$0] != nil }
            .map { (category: $0, items: grouped[$0]!) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                CozyBackground()

                if items.isEmpty {
                    emptyState
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 24) {
                            costSummaryCard
                            categorySections
                            Spacer(minLength: 40)
                        }
                        .padding(.top, 16)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("My Wishlist")
                        .font(CozyTheme.serifFont(size: 20, weight: .bold))
                        .foregroundColor(CozyTheme.espresso)
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(CozyTheme.warmStone)
                            .padding(8)
                            .background(Circle().fill(Color.white.opacity(0.6)))
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if !items.isEmpty {
                        Button { shareWishlist() } label: {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(CozyTheme.amberHearth)
                                .padding(8)
                                .background(Circle().fill(Color.white.opacity(0.6)))
                        }
                    }
                }
            }
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(activityItems: [shareText])
            }
        }
    }

    // MARK: - Cost Summary

    private var costSummaryCard: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Estimated Total")
                        .font(CozyTheme.bodyFont(size: 13, weight: .medium))
                        .foregroundColor(CozyTheme.warmStone)
                    Text("~$\(Int(totalEstimatedCost))")
                        .font(CozyTheme.serifFont(size: 32, weight: .bold))
                        .foregroundColor(CozyTheme.espresso)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(items.count)")
                        .font(CozyTheme.serifFont(size: 28, weight: .bold))
                        .foregroundColor(CozyTheme.amberHearth)
                    Text(items.count == 1 ? "item" : "items")
                        .font(CozyTheme.bodyFont(size: 13, weight: .medium))
                        .foregroundColor(CozyTheme.warmStone)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white.opacity(0.8))
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .fill(CozyTheme.linenWhite.opacity(0.3))
                )
                .shadow(color: CozyTheme.walnutBrown.opacity(0.06), radius: 16, x: 0, y: 8)
                .shadow(color: CozyTheme.amberHearth.opacity(0.04), radius: 8, x: 0, y: 2)
        )
        .padding(.horizontal, 24)
    }

    // MARK: - Category Sections

    private var categorySections: some View {
        VStack(spacing: 20) {
            ForEach(groupedItems, id: \.category) { group in
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 10) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(group.category.color.opacity(0.12))
                                .frame(width: 34, height: 34)

                            Image(systemName: group.category.icon)
                                .font(.system(size: 15))
                                .foregroundColor(group.category.color)
                        }

                        Text(group.category.rawValue)
                            .font(CozyTheme.serifFont(size: 18, weight: .semibold))
                            .foregroundColor(CozyTheme.espresso)

                        Spacer()

                        Text("\(group.items.count)")
                            .font(CozyTheme.bodyFont(size: 13, weight: .semibold))
                            .foregroundColor(CozyTheme.warmStone)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(CozyTheme.softClay.opacity(0.15))
                            )
                    }

                    ForEach(group.items, id: \.id) { item in
                        wishlistItemCard(item)
                    }
                }
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Item Card

    private func wishlistItemCard(_ item: WishlistItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .font(CozyTheme.serifFont(size: 16, weight: .semibold))
                        .foregroundColor(CozyTheme.espresso)

                    Text(item.roomType)
                        .font(CozyTheme.bodyFont(size: 12, weight: .medium))
                        .foregroundColor(CozyTheme.warmStone)
                }

                Spacer()

                Text(item.estimatedPrice)
                    .font(CozyTheme.bodyFont(size: 14, weight: .semibold))
                    .foregroundColor(CozyTheme.amberHearth)
            }

            Text(item.itemDescription)
                .font(CozyTheme.bodyFont(size: 13))
                .foregroundColor(CozyTheme.espresso.opacity(0.7))
                .lineSpacing(3)
                .lineLimit(2)

            if let url = item.amazonURL {
                Link(destination: url) {
                    HStack(spacing: 6) {
                        Image(systemName: "bag.fill")
                            .font(.system(size: 12))
                        Text("Find on Amazon")
                            .font(CozyTheme.bodyFont(size: 13, weight: .semibold))
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(CozyTheme.amberGradient)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.8))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(CozyTheme.linenWhite.opacity(0.3))
                )
                .shadow(color: CozyTheme.walnutBrown.opacity(0.04), radius: 10, x: 0, y: 4)
        )
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    deleteItem(item)
                }
            } label: {
                Label("Remove", systemImage: "trash")
            }
        }
        .contextMenu {
            Button(role: .destructive) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    deleteItem(item)
                }
            } label: {
                Label("Remove from Wishlist", systemImage: "heart.slash")
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(CozyTheme.honeyGold.opacity(0.15))
                    .frame(width: 120, height: 120)

                Image(systemName: "heart.text.clipboard")
                    .font(.system(size: 48))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [CozyTheme.amberHearth, CozyTheme.firesideClay],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            VStack(spacing: 8) {
                Text("Your Wishlist is Empty")
                    .font(CozyTheme.serifFont(size: 22, weight: .bold))
                    .foregroundColor(CozyTheme.espresso)

                Text("Tap the heart on any item to save\nit here for later")
                    .font(CozyTheme.bodyFont(size: 15))
                    .foregroundColor(CozyTheme.warmStone)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
        }
        .padding(40)
    }

    // MARK: - Actions

    private func deleteItem(_ item: WishlistItem) {
        modelContext.delete(item)
        try? modelContext.save()
    }

    private func shareWishlist() {
        var text = "🏠 My Cozify Wishlist\n"
        text += "━━━━━━━━━━━━━━━━━━━\n\n"

        for group in groupedItems {
            text += "\(group.category.rawValue)\n"
            for item in group.items {
                text += "  • \(item.name) — \(item.estimatedPrice)\n"
            }
            text += "\n"
        }

        text += "━━━━━━━━━━━━━━━━━━━\n"
        text += "Estimated total: ~$\(Int(totalEstimatedCost))\n"
        text += "\(items.count) items • Made with Cozify"

        shareText = text
        showShareSheet = true
    }
}

// MARK: - Share Sheet

private struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
