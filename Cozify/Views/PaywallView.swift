import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var subscription = SubscriptionService.shared
    @State private var isPurchasing = false
    @State private var showRestoreConfirmation = false

    var body: some View {
        NavigationStack {
            ZStack {
                CozyBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {
                        headerSection
                        comparisonCard
                        featureList
                        subscribeButton
                        restoreLink
                        termsSection
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 50)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                        .font(CozyTheme.serifFont(size: 16, weight: .semibold))
                        .foregroundColor(CozyTheme.amberHearth)
                }
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [CozyTheme.honeyGold.opacity(0.5), CozyTheme.amberHearth.opacity(0.2), Color.clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 80
                        )
                    )
                    .frame(width: 140, height: 140)

                Image(systemName: "sparkles")
                    .font(.system(size: 48, weight: .medium))
                    .foregroundStyle(CozyTheme.amberGradient)
            }

            Text("Upgrade to Cozify Pro")
                .font(CozyTheme.serifFont(size: 28, weight: .bold))
                .foregroundColor(CozyTheme.espresso)
                .multilineTextAlignment(.center)

            Text("unlimited cozy transformations\nand premium features")
                .font(CozyTheme.serifFont(size: 16))
                .foregroundColor(CozyTheme.walnutBrown.opacity(0.7))
                .italic()
                .multilineTextAlignment(.center)
                .lineSpacing(4)
        }
        .padding(.top, 20)
    }

    // MARK: - Comparison Card

    private var comparisonCard: some View {
        HStack(spacing: 0) {
            tierColumn(title: "Free", features: [
                ("3 transforms / month", true),
                ("Basic styles", true),
                ("History", true),
                ("Unlimited transforms", false),
                ("All premium styles", false),
                ("Priority processing", false),
                ("Widgets", false)
            ])

            Rectangle()
                .fill(CozyTheme.honeyGold.opacity(0.3))
                .frame(width: 1)

            tierColumn(title: "Pro", features: [
                ("3 transforms / month", true),
                ("Basic styles", true),
                ("History", true),
                ("Unlimited transforms", true),
                ("All premium styles", true),
                ("Priority processing", true),
                ("Widgets", true)
            ], isPro: true)
        }
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white.opacity(0.8))
                .shadow(color: CozyTheme.walnutBrown.opacity(0.08), radius: 20, y: 10)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(CozyTheme.honeyGold.opacity(0.25), lineWidth: 1)
        )
    }

    private func tierColumn(title: String, features: [(String, Bool)], isPro: Bool = false) -> some View {
        VStack(spacing: 12) {
            Text(title)
                .font(CozyTheme.serifFont(size: 20, weight: .bold))
                .foregroundColor(isPro ? CozyTheme.amberHearth : CozyTheme.espresso)
                .padding(.top, 18)

            if isPro {
                Text(priceText)
                    .font(CozyTheme.bodyFont(size: 14, weight: .semibold))
                    .foregroundColor(CozyTheme.walnutBrown)
            } else {
                Text("$0")
                    .font(CozyTheme.bodyFont(size: 14, weight: .semibold))
                    .foregroundColor(CozyTheme.warmStone)
            }

            VStack(spacing: 10) {
                ForEach(Array(features.enumerated()), id: \.offset) { _, feature in
                    HStack(spacing: 6) {
                        Image(systemName: feature.1 ? "checkmark.circle.fill" : "xmark.circle")
                            .font(.system(size: 14))
                            .foregroundColor(feature.1 ? CozyTheme.amberHearth : CozyTheme.warmStone.opacity(0.4))

                        Text(feature.0)
                            .font(CozyTheme.bodyFont(size: 12))
                            .foregroundColor(feature.1 ? CozyTheme.espresso : CozyTheme.warmStone.opacity(0.5))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 18)
        }
        .frame(maxWidth: .infinity)
        .background(isPro ? CozyTheme.honeyGold.opacity(0.06) : Color.clear)
    }

    // MARK: - Feature List

    private var featureList: some View {
        VStack(alignment: .leading, spacing: 16) {
            featureRow(icon: "infinity", title: "Unlimited Transformations", subtitle: "Transform every room in your home")
            featureRow(icon: "paintpalette.fill", title: "All Premium Styles", subtitle: "Hygge, Wabi-Sabi, Boho, Rustic & more")
            featureRow(icon: "bolt.fill", title: "Priority Processing", subtitle: "Faster AI generation times")
            featureRow(icon: "square.grid.2x2.fill", title: "Home Screen Widgets", subtitle: "Daily cozy tips on your home screen")
        }
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white.opacity(0.6))
                .shadow(color: CozyTheme.walnutBrown.opacity(0.04), radius: 12, y: 6)
        )
    }

    private func featureRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(CozyTheme.amberGradient)
                .frame(width: 36, height: 36)
                .background(
                    Circle()
                        .fill(CozyTheme.honeyGold.opacity(0.15))
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(CozyTheme.serifFont(size: 16, weight: .semibold))
                    .foregroundColor(CozyTheme.espresso)
                Text(subtitle)
                    .font(CozyTheme.bodyFont(size: 13))
                    .foregroundColor(CozyTheme.warmStone)
            }
        }
    }

    // MARK: - Subscribe Button

    private var subscribeButton: some View {
        Button {
            Task {
                isPurchasing = true
                await subscription.purchase()
                isPurchasing = false
                if subscription.isPro { dismiss() }
            }
        } label: {
            HStack(spacing: 10) {
                if isPurchasing {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "sparkles")
                        .font(.system(size: 18, weight: .semibold))
                }
                Text(isPurchasing ? "Processing..." : "Subscribe for \(priceText)/month")
                    .font(CozyTheme.serifFont(size: 18, weight: .bold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(CozyTheme.amberGradient)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: CozyTheme.amberHearth.opacity(0.4), radius: 16, y: 8)
        }
        .disabled(isPurchasing)
        .buttonStyle(ScaleButtonStyle())

        .overlay(alignment: .bottom) {
            if let error = subscription.purchaseError {
                Text(error)
                    .font(CozyTheme.bodyFont(size: 12))
                    .foregroundColor(CozyTheme.mulledBerry)
                    .padding(.top, 8)
                    .offset(y: 26)
            }
        }
    }

    // MARK: - Restore

    private var restoreLink: some View {
        Button {
            Task {
                await subscription.restorePurchases()
                showRestoreConfirmation = true
            }
        } label: {
            Text("Restore Purchases")
                .font(CozyTheme.bodyFont(size: 15, weight: .medium))
                .foregroundColor(CozyTheme.amberHearth)
        }
        .alert("Restore Complete", isPresented: $showRestoreConfirmation) {
            Button("OK") {
                if subscription.isPro { dismiss() }
            }
        } message: {
            Text(subscription.isPro
                 ? "Your Cozify Pro subscription has been restored!"
                 : "No active subscription found. If you believe this is an error, contact support.")
        }
    }

    // MARK: - Terms

    private var termsSection: some View {
        VStack(spacing: 6) {
            Text("Payment will be charged to your Apple ID account at confirmation of purchase. Subscription automatically renews unless cancelled at least 24 hours before the end of the current period.")
                .font(CozyTheme.bodyFont(size: 11))
                .foregroundColor(CozyTheme.warmStone)
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            HStack(spacing: 16) {
                Link("Terms of Use", destination: URL(string: "https://cozify.app/terms")!)
                Link("Privacy Policy", destination: URL(string: "https://cozify.app/privacy")!)
            }
            .font(CozyTheme.bodyFont(size: 12, weight: .medium))
            .foregroundColor(CozyTheme.amberHearth.opacity(0.8))
        }
        .padding(.top, 4)
    }

    // MARK: - Helpers

    private var priceText: String {
        subscription.products.first?.displayPrice ?? "$4.99"
    }
}

#Preview {
    PaywallView()
}
