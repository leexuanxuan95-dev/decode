import Foundation
import StoreKit

/// Real StoreKit 2 surface for the three Pro tiers.
///
/// Why this exists alongside `AppStore.isPro`: AppStore is the single
/// in-memory truth used by views. SubscriptionStore is the StoreKit 2
/// adapter that fetches Product metadata and pushes purchase results
/// back into AppStore. The paywall reads `products` for prices, calls
/// `purchase(_:)` on tap, and flips `app.isPro` on success.
@MainActor
final class SubscriptionStore: ObservableObject {

    static let productIDs: Set<String> = [
        "com.atrium.decode.pro.monthly",
        "com.atrium.decode.pro.yearly",
        "com.atrium.decode.lifetime"
    ]

    @Published private(set) var products: [Product] = []
    @Published private(set) var purchaseInFlight: Bool = false
    @Published private(set) var lastError: String?

    private var updatesTask: Task<Void, Never>?

    init() {
        // Listen for cross-device transaction updates (e.g. family share,
        // refunds, async completions started in another session).
        updatesTask = Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard let self else { return }
                await self.handle(transactionResult: result, fromUpdates: true)
            }
        }
    }

    deinit { updatesTask?.cancel() }

    // MARK: - Loading

    func loadProducts() async {
        do {
            let fetched = try await Product.products(for: Self.productIDs)
            // Order: monthly, yearly, lifetime — matches the paywall row order.
            self.products = fetched.sorted { lhs, rhs in
                Self.sortRank(lhs.id) < Self.sortRank(rhs.id)
            }
        } catch {
            self.lastError = "Could not load products: \(error.localizedDescription)"
        }
    }

    private static func sortRank(_ id: String) -> Int {
        switch id {
        case "com.atrium.decode.pro.monthly":   return 0
        case "com.atrium.decode.pro.yearly":    return 1
        case "com.atrium.decode.lifetime":      return 2
        default:                                 return 99
        }
    }

    // MARK: - Purchase

    /// Returns true on confirmed entitlement (caller should flip
    /// AppStore.isPro). Returns false on user cancel / pending / failure.
    @discardableResult
    func purchase(_ product: Product) async -> Bool {
        purchaseInFlight = true
        defer { purchaseInFlight = false }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                return await handle(verification: verification)
            case .userCancelled:
                return false
            case .pending:
                lastError = "Purchase pending — we'll unlock once it clears."
                return false
            @unknown default:
                return false
            }
        } catch {
            lastError = "Purchase failed: \(error.localizedDescription)"
            return false
        }
    }

    /// Restore: scan currentEntitlements for any of our product IDs and
    /// return true if any is active.
    func restore() async -> Bool {
        var unlocked = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let tx) = result,
               Self.productIDs.contains(tx.productID) {
                unlocked = true
            }
        }
        if !unlocked {
            lastError = "No active Decode Pro purchase found on this Apple ID."
        }
        return unlocked
    }

    // MARK: - Internal

    private func handle(verification: VerificationResult<Transaction>) async -> Bool {
        switch verification {
        case .verified(let tx):
            await tx.finish()
            return Self.productIDs.contains(tx.productID)
        case .unverified(_, let err):
            lastError = "Could not verify purchase: \(err.localizedDescription)"
            return false
        }
    }

    private func handle(transactionResult: VerificationResult<Transaction>,
                        fromUpdates: Bool) async {
        // Async background updates — we don't toggle UI state from here;
        // AppStore polls `currentEntitlements` at launch instead.
        if case .verified(let tx) = transactionResult {
            await tx.finish()
        }
    }

    // MARK: - Helpers

    func product(for id: String) -> Product? {
        products.first(where: { $0.id == id })
    }
}
