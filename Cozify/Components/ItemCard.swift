import SwiftUI
import ARKit

struct ItemCard: View {
    let item: CozyItem
    var roomType: String = ""
    @State private var isExpanded = false
    @State private var product: AmazonProduct?
    @State private var isLoadingProduct = false
    @State private var showARPreview = false

    private static let arSupported = ARWorldTrackingConfiguration.isSupported

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            headerRow
            if isExpanded {
                expandedContent
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.8))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(CozyTheme.linenWhite.opacity(0.3))
                )
                .shadow(color: CozyTheme.walnutBrown.opacity(0.05), radius: 12, x: 0, y: 5)
                .shadow(color: CozyTheme.amberHearth.opacity(0.03), radius: 6, x: 0, y: 2)
        )
    }

    // MARK: - Header

    private var headerRow: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 13)
                    .fill(item.category.color.opacity(0.12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 13)
                            .stroke(item.category.color.opacity(0.1), lineWidth: 1)
                    )
                    .frame(width: 46, height: 46)

                Image(systemName: item.category.icon)
                    .font(.system(size: 19))
                    .foregroundColor(item.category.color)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(CozyTheme.serifFont(size: 16, weight: .semibold))
                    .foregroundColor(CozyTheme.espresso)
                Text(item.category.rawValue)
                    .font(CozyTheme.bodyFont(size: 13, weight: .medium))
                    .foregroundColor(CozyTheme.warmStone)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(product?.currentPrice ?? item.estimatedPrice)
                    .font(CozyTheme.bodyFont(size: 14, weight: .semibold))
                    .foregroundColor(CozyTheme.amberHearth)

                HStack(spacing: 6) {
                    if let product = product, product.isPrime {
                        primeBadge
                    }
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(CozyTheme.warmStone)
                }
            }
        }
        .padding(16)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                isExpanded.toggle()
            }
        }
    }

    // MARK: - Expanded Content

    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            warmDivider

            if let product = product {
                richProductCard(product)
            }

            if isLoadingProduct {
                HStack {
                    Spacer()
                    ProgressView()
                        .tint(CozyTheme.amberHearth)
                    Spacer()
                }
                .padding(.vertical, 4)
            }

            Text(item.description)
                .font(CozyTheme.bodyFont(size: 14))
                .foregroundColor(CozyTheme.espresso.opacity(0.8))
                .lineSpacing(5)

            amazonButton
            findSimilarButton

            if Self.arSupported {
                arPreviewButton
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .move(edge: .top)),
            removal: .opacity
        ))
        .task {
            await loadProductIfNeeded()
        }
        .sheet(isPresented: $showARPreview) {
            ARPreviewView(item: item)
        }
    }

    // MARK: - Rich Product Card

    private func richProductCard(_ product: AmazonProduct) -> some View {
        HStack(alignment: .top, spacing: 14) {
            if let imageURL = product.imageLink {
                AsyncImage(url: imageURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    case .failure:
                        productPlaceholder
                    case .empty:
                        ProgressView()
                            .tint(CozyTheme.amberHearth)
                    @unknown default:
                        productPlaceholder
                    }
                }
                .frame(width: 80, height: 80)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(CozyTheme.linenWhite.opacity(0.5))
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(product.title)
                    .font(CozyTheme.bodyFont(size: 13, weight: .medium))
                    .foregroundColor(CozyTheme.espresso)
                    .lineLimit(2)

                if let rating = product.rating {
                    starRatingView(rating, reviewCount: product.reviewCount)
                }

                HStack(spacing: 6) {
                    if let price = product.currentPrice {
                        Text(price)
                            .font(CozyTheme.bodyFont(size: 15, weight: .bold))
                            .foregroundColor(CozyTheme.amberHearth)
                    }
                    if let listPrice = product.listPrice {
                        Text(listPrice)
                            .font(CozyTheme.bodyFont(size: 12))
                            .foregroundColor(CozyTheme.warmStone)
                            .strikethrough(color: CozyTheme.warmStone)
                    }
                }

                if product.isPrime {
                    primeBadge
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(CozyTheme.candlelitCream.opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(CozyTheme.honeyGold.opacity(0.2), lineWidth: 1)
                )
        )
    }

    // MARK: - Subviews

    private var warmDivider: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [CozyTheme.honeyGold.opacity(0.3), CozyTheme.softClay.opacity(0.2), Color.clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 1)
    }

    private var productPlaceholder: some View {
        ZStack {
            CozyTheme.linenWhite.opacity(0.5)
            Image(systemName: item.category.icon)
                .font(.system(size: 24))
                .foregroundColor(CozyTheme.warmStone.opacity(0.5))
        }
    }

    private func starRatingView(_ rating: Double, reviewCount: Int?) -> some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { star in
                Image(systemName: starIcon(for: star, rating: rating))
                    .font(.system(size: 10))
                    .foregroundColor(CozyTheme.amberHearth)
            }
            if let count = reviewCount {
                Text("(\(count))")
                    .font(CozyTheme.bodyFont(size: 11))
                    .foregroundColor(CozyTheme.warmStone)
            }
        }
    }

    private func starIcon(for position: Int, rating: Double) -> String {
        let threshold = Double(position)
        if rating >= threshold {
            return "star.fill"
        } else if rating >= threshold - 0.5 {
            return "star.leadinghalf.filled"
        }
        return "star"
    }

    private var primeBadge: some View {
        HStack(spacing: 3) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 10))
            Text("Prime")
                .font(CozyTheme.bodyFont(size: 11, weight: .semibold))
        }
        .foregroundColor(CozyTheme.burntAmber)
        .padding(.horizontal, 7)
        .padding(.vertical, 3)
        .background(
            Capsule()
                .fill(CozyTheme.honeyGold.opacity(0.15))
        )
    }

    @ViewBuilder
    private var amazonButton: some View {
        let destination = product?.productLink ?? affiliateURL(for: item.amazonSearchURL)
        let buttonLabel = product != nil ? "View on Amazon" : "Find on Amazon"

        if let url = destination {
            Link(destination: url) {
                HStack(spacing: 8) {
                    Image(systemName: "bag.fill")
                        .font(.system(size: 14))
                    Text(buttonLabel)
                        .font(CozyTheme.serifFont(size: 15, weight: .semibold))
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 13)
                .background(
                    ZStack {
                        CozyTheme.amberGradient
                        LinearGradient(
                            colors: [Color.white.opacity(0.15), Color.clear],
                            startPoint: .top,
                            endPoint: .center
                        )
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: CozyTheme.amberHearth.opacity(0.3), radius: 8, x: 0, y: 4)
            }
        }
    }

    @ViewBuilder
    private var findSimilarButton: some View {
        let broaderQuery = "\(item.category.rawValue) \(item.name.components(separatedBy: " ").prefix(2).joined(separator: " "))"
        if let url = AmazonService.shared.fallbackSearchURL(for: broaderQuery) {
            Link(destination: url) {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 12))
                    Text("Find Similar")
                        .font(CozyTheme.bodyFont(size: 13, weight: .medium))
                    Spacer()
                    Text("budget · mid · premium")
                        .font(CozyTheme.bodyFont(size: 10))
                        .foregroundColor(CozyTheme.warmStone)
                }
                .foregroundColor(CozyTheme.espresso)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.6))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(CozyTheme.softClay.opacity(0.3), lineWidth: 1)
                        )
                )
            }
        }
    }

    private var arPreviewButton: some View {
        Button { showARPreview = true } label: {
            HStack(spacing: 8) {
                Image(systemName: "arkit")
                    .font(.system(size: 14))
                Text("See in AR")
                    .font(CozyTheme.serifFont(size: 15, weight: .semibold))
                Spacer()
                Image(systemName: "cube.transparent")
                    .font(.system(size: 12, weight: .bold))
            }
            .foregroundColor(CozyTheme.espresso)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(CozyTheme.sageGreen.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }

    private func affiliateURL(for urlString: String) -> URL? {
        let tag = AmazonService.shared.partnerTag
        guard !tag.isEmpty else { return URL(string: urlString) }
        if urlString.contains("tag=") { return URL(string: urlString) }
        let separator = urlString.contains("?") ? "&" : "?"
        return URL(string: "\(urlString)\(separator)tag=\(tag)")
    }

    // MARK: - Data Loading

    private func loadProductIfNeeded() async {
        guard product == nil, !isLoadingProduct, AmazonService.shared.hasCredentials else { return }
        isLoadingProduct = true
        defer { isLoadingProduct = false }
        product = try? await AmazonService.shared.fetchProductDetails(for: item.name)
    }
}
