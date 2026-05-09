import Foundation
import SwiftUI
import StoreKit

/// App-wide observable state. Holds:
/// - the on-disk relationship + history store
/// - the subscription/Pro flag
/// - the onboarding-seen flag
/// - the currently-active workflow (which message is being decoded)
@MainActor
final class AppStore: ObservableObject {
    @Published var hasSeenOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasSeenOnboarding, forKey: Self.kSeenOnboarding) }
    }
    @Published var isPro: Bool {
        didSet { UserDefaults.standard.set(isPro, forKey: Self.kIsPro) }
    }
    @Published var freeDecodesUsedThisMonth: Int {
        didSet { UserDefaults.standard.set(freeDecodesUsedThisMonth, forKey: Self.kFreeUsed) }
    }

    /// Currently-selected relationship preset for the input screen.
    @Published var selectedRelationshipId: UUID?
    /// The most recently decoded message — drives the Decoded screen.
    @Published var currentDecoded: DecodedMessage?
    /// Drafts for the reply composer.
    @Published var currentDrafts: [ReplyDraft] = []
    /// Per-tone regen counters (taps of "regenerate" on each card).
    @Published var regenByTone: [ReplyDraft.Tone: Int] = [:]
    /// Per-tone user-edited overrides.
    @Published var editedBodyByTone: [ReplyDraft.Tone: String] = [:]

    let store: RelationshipStore
    let subscriptions = SubscriptionStore()

    private static let kSeenOnboarding = "decode.seenOnboarding"
    private static let kIsPro          = "decode.isPro"
    private static let kFreeUsed       = "decode.freeUsed"

    static let freeMonthlyQuota = 5

    init(store: RelationshipStore = RelationshipStore()) {
        self.store = store
        self.hasSeenOnboarding = UserDefaults.standard.bool(forKey: Self.kSeenOnboarding)
        self.isPro = UserDefaults.standard.bool(forKey: Self.kIsPro)
        self.freeDecodesUsedThisMonth = UserDefaults.standard.integer(forKey: Self.kFreeUsed)
        self.selectedRelationshipId = store.relationships.first?.id
    }

    // MARK: - Decode flow

    var canDecode: Bool {
        isPro || freeDecodesUsedThisMonth < Self.freeMonthlyQuota
    }

    var decodesRemainingCopy: String {
        if isPro { return "Pro · unlimited decodes" }
        let remaining = max(0, Self.freeMonthlyQuota - freeDecodesUsedThisMonth)
        return "\(remaining) of \(Self.freeMonthlyQuota) free decodes left this month"
    }

    func decode(message: String) {
        guard canDecode,
              let id = selectedRelationshipId,
              let r = store.relationships.first(where: { $0.id == id })
        else { return }

        let result = DecodeEngine.decode(message, relationship: r)
        let drafts = ReplyEngine.generateAll(for: message, relationship: r)

        currentDecoded = result
        currentDrafts = drafts
        regenByTone = [:]
        editedBodyByTone = [:]

        store.append(decoded: result)
        store.touchLastUsed(id)
        if !isPro { freeDecodesUsedThisMonth += 1 }

        // Update learned-summary line on the relationship card if we have a
        // strong cultural cue.
        if let firstCue = result.meantLines.first?.highlight,
           !firstCue.isEmpty,
           firstCue.count < 30 {
            store.updateLearnedSummary(id, summary: "uses \(firstCue) — \(result.needLine)")
        }
    }

    /// Regenerate a single tone's draft.
    func regenerate(tone: ReplyDraft.Tone) {
        guard let original = currentDecoded?.original,
              let id = selectedRelationshipId,
              let r = store.relationships.first(where: { $0.id == id })
        else { return }

        let next = (regenByTone[tone] ?? 0) + 1
        regenByTone[tone] = next
        let draft = ReplyEngine.generate(tone: tone,
                                          for: original,
                                          relationship: r,
                                          regen: next)
        if let idx = currentDrafts.firstIndex(where: { $0.tone == tone }) {
            currentDrafts[idx] = draft
        } else {
            currentDrafts.append(draft)
        }
        // User-edit override is invalidated when we regenerate.
        editedBodyByTone[tone] = nil
    }

    /// User finished editing a draft inline — store the override.
    func setEdited(tone: ReplyDraft.Tone, body: String) {
        editedBodyByTone[tone] = body
    }

    func body(for tone: ReplyDraft.Tone) -> String {
        if let edited = editedBodyByTone[tone] { return edited }
        return currentDrafts.first(where: { $0.tone == tone })?.body ?? ""
    }

    // MARK: - Subscription

    /// Refresh entitlements from StoreKit 2 — call at launch.
    func refreshEntitlements() async {
        await subscriptions.loadProducts()
        // currentEntitlements drives isPro authoritatively.
        var hasActive = false
        for await result in StoreKit.Transaction.currentEntitlements {
            if case .verified(let tx) = result,
               SubscriptionStore.productIDs.contains(tx.productID) {
                hasActive = true
            }
        }
        isPro = hasActive
    }

    /// User tapped "go pro · $X" on the paywall. Returns true on success.
    @discardableResult
    func purchase(productID: String) async -> Bool {
        guard let product = subscriptions.product(for: productID) else { return false }
        let ok = await subscriptions.purchase(product)
        if ok { isPro = true }
        return ok
    }

    /// User tapped "restore purchase".
    @discardableResult
    func restorePurchases() async -> Bool {
        let ok = await subscriptions.restore()
        if ok { isPro = true }
        return ok
    }

    /// DEBUG / Sandbox shortcut for tests + screenshot mode.
    func unlockProForTesting() { isPro = true }

    func resetMonthlyQuota() { freeDecodesUsedThisMonth = 0 }
}
