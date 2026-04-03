import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                CozyBackground()

                if appState.transformationHistory.isEmpty {
                    emptyState
                } else {
                    historyList
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(CozyTheme.serifFont(size: 16, weight: .semibold))
                        .foregroundColor(CozyTheme.amberHearth)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [CozyTheme.honeyGold.opacity(0.2), Color.clear],
                            center: .center,
                            startRadius: 5,
                            endRadius: 55
                        )
                    )
                    .frame(width: 110, height: 110)

                Image(systemName: "book.closed.fill")
                    .font(.system(size: 40))
                    .foregroundColor(CozyTheme.warmStone)
            }

            Text("No Transformations Yet")
                .font(CozyTheme.serifFont(size: 22, weight: .bold))
                .foregroundColor(CozyTheme.espresso)

            Text("your cozy creations will\nappear here")
                .font(CozyTheme.serifFont(size: 16))
                .foregroundColor(CozyTheme.walnutBrown.opacity(0.7))
                .italic()
                .multilineTextAlignment(.center)
                .lineSpacing(4)
        }
    }

    private var historyList: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 14) {
                ForEach(appState.transformationHistory) { result in
                    historyCard(result)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 40)
        }
    }

    private func historyCard(_ result: TransformationResult) -> some View {
        HStack(spacing: 14) {
            if let transformed = result.transformedImage {
                Image(uiImage: transformed)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 76, height: 76)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(CozyTheme.honeyGold.opacity(0.2), lineWidth: 1)
                    )
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(result.roomType)
                    .font(CozyTheme.serifFont(size: 17, weight: .semibold))
                    .foregroundColor(CozyTheme.espresso)

                Text("\(result.items.count) cozy items")
                    .font(CozyTheme.bodyFont(size: 14))
                    .foregroundColor(CozyTheme.warmStone)

                Text(result.date, style: .relative)
                    .font(CozyTheme.bodyFont(size: 12))
                    .foregroundColor(CozyTheme.warmStone.opacity(0.7))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(CozyTheme.softClay)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.75))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(CozyTheme.linenWhite.opacity(0.3))
                )
                .shadow(color: CozyTheme.walnutBrown.opacity(0.04), radius: 10, x: 0, y: 4)
        )
        .onTapGesture {
            dismiss()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                    appState.currentScreen = .results(result)
                }
            }
        }
    }
}
