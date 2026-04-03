import SwiftUI
import UIKit

struct ResultsView: View {
    @EnvironmentObject var appState: AppState
    let result: TransformationResult

    @State private var showItems = false
    @State private var selectedCategory: ItemCategory?
    @State private var showShareSheet = false
    @State private var shareItems: [Any] = []
    @State private var isRegenerating = false
    @State private var regenerateError: String?
    @State private var showStoryShareSheet = false
    @State private var storyShareItems: [Any] = []
    @State private var isGeneratingVideo = false
    @State private var videoURL: URL?
    @State private var showVideoShare = false
    @State private var videoError: String?

    private var filteredItems: [CozyItem] {
        if let category = selectedCategory {
            return result.items.filter { $0.category == category }
        }
        return result.items
    }

    private var activeCategories: [ItemCategory] {
        let categories = Set(result.items.map(\.category))
        return ItemCategory.allCases.filter { categories.contains($0) }
    }

    var body: some View {
        VStack(spacing: 0) {
            navBar

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    imageComparisonSection
                    summarySection
                    regenerateSection
                    videoSection
                    categoryFilter
                    itemsListSection
                }
                .padding(.bottom, 50)
            }
        }
        .sheet(isPresented: $showShareSheet, onDismiss: { shareItems = [] }) {
            ShareActivityView(activityItems: shareItems)
        }
        .sheet(isPresented: $showStoryShareSheet, onDismiss: { storyShareItems = [] }) {
            ShareActivityView(activityItems: storyShareItems)
        }
        .sheet(isPresented: $showVideoShare, onDismiss: { videoURL = nil }) {
            if let url = videoURL {
                ShareActivityView(activityItems: [url])
            }
        }
    }

    // MARK: - Navigation

    private var navBar: some View {
        HStack {
            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    appState.currentScreen = .home
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 13))
                        .foregroundColor(CozyTheme.amberHearth)
                    Text("Home")
                        .font(CozyTheme.bodyFont(size: 16, weight: .medium))
                }
                .foregroundColor(CozyTheme.espresso)
            }

            Spacer()

            HStack(spacing: 12) {
                Button { shareResults() } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 14, weight: .medium))
                        Text("Share")
                            .font(CozyTheme.bodyFont(size: 13, weight: .semibold))
                    }
                    .foregroundColor(CozyTheme.espresso)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(0.75))
                            .shadow(color: CozyTheme.walnutBrown.opacity(0.06), radius: 4, x: 0, y: 2)
                    )
                }
                .buttonStyle(ScaleButtonStyle())

                Button { shareToStories() } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "camera.on.rectangle")
                            .font(.system(size: 14, weight: .medium))
                        Text("Stories")
                            .font(CozyTheme.bodyFont(size: 13, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(
                        Capsule()
                            .fill(CozyTheme.amberGradient)
                            .shadow(color: CozyTheme.amberHearth.opacity(0.3), radius: 4, x: 0, y: 2)
                    )
                }
                .buttonStyle(ScaleButtonStyle())
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    // MARK: - Before / After

    private var imageComparisonSection: some View {
        VStack(spacing: 10) {
            if let transformedImage = result.transformedImage {
                BeforeAfterView(
                    beforeImage: result.originalImage,
                    afterImage: transformedImage
                )
                .frame(height: 280)
                .padding(.horizontal, 24)
            }

            Text("slide to compare")
                .font(CozyTheme.serifFont(size: 13))
                .foregroundColor(CozyTheme.warmStone)
                .italic()
        }
    }

    // MARK: - Summary

    private var summarySection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text("Your Cozy \(result.roomType)")
                    .font(CozyTheme.serifFont(size: 26, weight: .bold))
                    .foregroundColor(CozyTheme.espresso)

                Text(result.roomType)
                    .font(CozyTheme.bodyFont(size: 11, weight: .semibold))
                    .foregroundColor(CozyTheme.amberHearth)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(CozyTheme.honeyGold.opacity(0.15))
                    )
            }

            Text("\(result.items.count) items to bring the warmth home")
                .font(CozyTheme.serifFont(size: 15))
                .foregroundColor(CozyTheme.walnutBrown.opacity(0.7))
                .italic()

            if let budget = appState.budgetAmount {
                let total = estimatedTotal
                HStack(spacing: 6) {
                    Image(systemName: total <= budget ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .font(.system(size: 13))
                        .foregroundColor(total <= budget ? CozyTheme.mossGreen : CozyTheme.firesideClay)
                    Text("~$\(Int(total)) of $\(Int(budget)) budget")
                        .font(CozyTheme.bodyFont(size: 13, weight: .semibold))
                        .foregroundColor(total <= budget ? CozyTheme.mossGreen : CozyTheme.firesideClay)
                }
                .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 28)
    }

    private var estimatedTotal: Double {
        result.items.reduce(0) { sum, item in
            sum + parsePriceMidpoint(item.estimatedPrice)
        }
    }

    private func parsePriceMidpoint(_ price: String) -> Double {
        let digits = price.components(separatedBy: CharacterSet.decimalDigits.inverted)
            .compactMap { Double($0) }
        if digits.count >= 2 {
            return (digits[0] + digits[1]) / 2.0
        }
        return digits.first ?? 0
    }

    // MARK: - Regenerate

    private var regenerateSection: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                regenerateChip(title: "Try Again", icon: "arrow.clockwise", tweak: .same)
                regenerateChip(title: "More Cozy", icon: "flame.fill", tweak: .moreLikeThis)
                regenerateChip(title: "More Subtle", icon: "minus.circle", tweak: .lessLikeThis)
            }

            if isRegenerating {
                HStack(spacing: 8) {
                    ProgressView()
                        .tint(CozyTheme.amberHearth)
                    Text("Regenerating...")
                        .font(CozyTheme.bodyFont(size: 13, weight: .medium))
                        .foregroundColor(CozyTheme.walnutBrown)
                }
                .padding(.top, 4)
            }

            if let error = regenerateError {
                Text(error)
                    .font(CozyTheme.bodyFont(size: 13))
                    .foregroundColor(CozyTheme.firesideClay)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 28)
    }

    private func regenerateChip(title: String, icon: String, tweak: RegenerateTweak) -> some View {
        Button {
            regenerate(tweak: tweak)
        } label: {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                Text(title)
                    .font(CozyTheme.bodyFont(size: 13, weight: .semibold))
            }
            .foregroundColor(CozyTheme.espresso)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.75))
                    .shadow(color: CozyTheme.walnutBrown.opacity(0.06), radius: 6, x: 0, y: 3)
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(isRegenerating)
        .opacity(isRegenerating ? 0.5 : 1)
    }

    private func regenerate(tweak: RegenerateTweak) {
        isRegenerating = true
        regenerateError = nil
        Task {
            do {
                let newResult = try await AIService.shared.regenerateImage(
                    from: result,
                    style: appState.selectedStyle,
                    tweak: tweak
                )
                await MainActor.run {
                    isRegenerating = false
                    appState.addResult(newResult)
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                        appState.currentScreen = .results(newResult)
                    }
                }
            } catch {
                await MainActor.run {
                    isRegenerating = false
                    regenerateError = error.localizedDescription
                }
            }
        }
    }

    // MARK: - Video

    private var videoSection: some View {
        VStack(spacing: 10) {
            if result.transformedImage != nil {
                Button {
                    generateVideo()
                } label: {
                    HStack(spacing: 8) {
                        if isGeneratingVideo {
                            ProgressView()
                                .tint(.white)
                                .scaleEffect(0.85)
                        } else {
                            Image(systemName: "film")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        Text(isGeneratingVideo ? "Creating Video..." : "Create Video")
                            .font(CozyTheme.serifFont(size: 15, weight: .semibold))
                        Spacer()
                        if !isGeneratingVideo {
                            Text("5s walkthrough")
                                .font(CozyTheme.bodyFont(size: 11))
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 13)
                    .background(
                        ZStack {
                            LinearGradient(
                                colors: [CozyTheme.walnutBrown, CozyTheme.deepCocoa],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            LinearGradient(
                                colors: [Color.white.opacity(0.1), Color.clear],
                                startPoint: .top,
                                endPoint: .center
                            )
                        }
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(color: CozyTheme.walnutBrown.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .buttonStyle(ScaleButtonStyle())
                .disabled(isGeneratingVideo)
            }

            if let error = videoError {
                Text(error)
                    .font(CozyTheme.bodyFont(size: 12))
                    .foregroundColor(CozyTheme.firesideClay)
            }
        }
        .padding(.horizontal, 28)
    }

    private func generateVideo() {
        guard let afterImage = result.transformedImage else { return }
        isGeneratingVideo = true
        videoError = nil

        Task {
            do {
                let url = try await VideoGenerator.shared.generateVideo(
                    before: result.originalImage,
                    after: afterImage
                )
                await MainActor.run {
                    isGeneratingVideo = false
                    videoURL = url
                    showVideoShare = true
                }
            } catch {
                await MainActor.run {
                    isGeneratingVideo = false
                    videoError = error.localizedDescription
                }
            }
        }
    }

    // MARK: - Filter

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                filterChip(title: "All", category: nil, count: result.items.count)
                ForEach(activeCategories, id: \.self) { category in
                    filterChip(
                        title: category.rawValue,
                        category: category,
                        count: result.items.filter { $0.category == category }.count
                    )
                }
            }
            .padding(.horizontal, 28)
        }
    }

    private func filterChip(title: String, category: ItemCategory?, count: Int) -> some View {
        let isSelected = selectedCategory == category

        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                selectedCategory = category
            }
        } label: {
            HStack(spacing: 6) {
                if let cat = category {
                    Image(systemName: cat.icon)
                        .font(.system(size: 12))
                }
                Text(title)
                    .font(CozyTheme.bodyFont(size: 14, weight: .semibold))
                Text("\(count)")
                    .font(CozyTheme.bodyFont(size: 11, weight: .bold))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        Capsule()
                            .fill(isSelected
                                  ? Color.white.opacity(0.3)
                                  : CozyTheme.softClay.opacity(0.2))
                    )
            }
            .foregroundColor(isSelected ? .white : CozyTheme.espresso)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(isSelected
                          ? AnyShapeStyle(CozyTheme.amberGradient)
                          : AnyShapeStyle(Color.white.opacity(0.75)))
                    .shadow(
                        color: isSelected ? CozyTheme.amberHearth.opacity(0.3) : Color.clear,
                        radius: 8, x: 0, y: 4
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: - Items

    private var itemsListSection: some View {
        VStack(spacing: 12) {
            ForEach(Array(filteredItems.enumerated()), id: \.element.id) { index, item in
                ItemCard(item: item, roomType: result.roomType)
                    .opacity(showItems ? 1 : 0)
                    .offset(y: showItems ? 0 : 20)
                    .animation(
                        .spring(response: 0.5, dampingFraction: 0.8)
                        .delay(Double(index) * 0.08),
                        value: showItems
                    )
            }
        }
        .padding(.horizontal, 24)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                showItems = true
            }
        }
    }

    private func shareResults() {
        let card = ShareCardGenerator.generateShareCard(
            beforeImage: result.originalImage,
            afterImage: result.transformedImage,
            roomType: result.roomType,
            items: result.items
        )
        let summary = shareTextSummary()
        shareItems = [card, summary]
        showShareSheet = true
    }

    private func shareToStories() {
        let storyCard = ShareCardGenerator.generateInstagramStoryCard(
            beforeImage: result.originalImage,
            afterImage: result.transformedImage,
            roomType: result.roomType
        )
        storyShareItems = [storyCard]
        showStoryShareSheet = true
    }

    private func shareTextSummary() -> String {
        var lines: [String] = [
            "My cozy \(result.roomType) — from Cozify",
            ""
        ]
        for item in result.items {
            lines.append("• \(item.name) — \(item.estimatedPrice)")
        }
        return lines.joined(separator: "\n")
    }
}

// MARK: - Share sheet (UIActivityViewController)

struct ShareActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
        )
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
