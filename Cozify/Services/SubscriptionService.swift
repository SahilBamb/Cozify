import SwiftUI
import StoreKit

// MARK: - Subscription Service (StoreKit 2)

@MainActor
final class SubscriptionService: ObservableObject {
    static let shared = SubscriptionService()

    static let monthlyProductID = "com.cozify.pro.monthly"
    private static let freeMonthlyLimit = 3
    private static let transformCountKey = "com.cozify.free-transform-count"
    private static let transformResetKey = "com.cozify.free-transform-reset-date"

    @Published var isPro: Bool = false
    @Published var products: [Product] = []
    @Published var purchaseError: String?

    private var transactionListener: Task<Void, Never>?

    var canTransform: Bool {
        isPro || transformationsRemaining > 0
    }

    var transformationsRemaining: Int {
        guard !isPro else { return .max }
        resetCountIfNewMonth()
        let used = UserDefaults.standard.integer(forKey: Self.transformCountKey)
        return max(Self.freeMonthlyLimit - used, 0)
    }

    private init() {
        transactionListener = listenForTransactions()
        Task { await checkEntitlement() }
        Task { await loadProducts() }
    }

    deinit {
        transactionListener?.cancel()
    }

    // MARK: - Entitlement

    func checkEntitlement() async {
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            if transaction.productID == Self.monthlyProductID {
                isPro = true
                return
            }
        }
        isPro = false
    }

    // MARK: - Products

    func loadProducts() async {
        do {
            products = try await Product.products(for: [Self.monthlyProductID])
        } catch {
            purchaseError = error.localizedDescription
        }
    }

    // MARK: - Purchase

    func purchase() async {
        guard let product = products.first else {
            purchaseError = "Product not available. Please try again later."
            return
        }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                guard case .verified(let transaction) = verification else {
                    purchaseError = "Purchase could not be verified."
                    return
                }
                await transaction.finish()
                isPro = true
                purchaseError = nil

            case .userCancelled:
                break

            case .pending:
                purchaseError = "Purchase is pending approval."

            @unknown default:
                break
            }
        } catch {
            purchaseError = error.localizedDescription
        }
    }

    // MARK: - Restore

    func restorePurchases() async {
        try? await AppStore.sync()
        await checkEntitlement()
    }

    // MARK: - Free Tier Tracking

    func recordTransformation() {
        guard !isPro else { return }
        resetCountIfNewMonth()
        let current = UserDefaults.standard.integer(forKey: Self.transformCountKey)
        UserDefaults.standard.set(current + 1, forKey: Self.transformCountKey)
    }

    private func resetCountIfNewMonth() {
        let calendar = Calendar.current
        let now = Date()
        if let resetDate = UserDefaults.standard.object(forKey: Self.transformResetKey) as? Date {
            if !calendar.isDate(now, equalTo: resetDate, toGranularity: .month) {
                UserDefaults.standard.set(0, forKey: Self.transformCountKey)
                UserDefaults.standard.set(now, forKey: Self.transformResetKey)
            }
        } else {
            UserDefaults.standard.set(now, forKey: Self.transformResetKey)
        }
    }

    // MARK: - Transaction Listener

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard case .verified(let transaction) = result else { continue }
                await transaction.finish()
                await self?.checkEntitlement()
            }
        }
    }
}
