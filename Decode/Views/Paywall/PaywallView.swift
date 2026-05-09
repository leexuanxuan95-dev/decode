import SwiftUI
import StoreKit

/// Pro paywall — three tiers, hero animation, privacy line.
/// (Subscription is stubbed — `unlockProForTesting()` flips the flag.)
struct PaywallView: View {
    @EnvironmentObject var app: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var selected: Tier = .yearly
    @State private var pulse = false

    enum Tier: String, CaseIterable, Identifiable {
        case monthly, yearly, lifetime
        var id: String { rawValue }

        var productID: String {
            switch self {
            case .monthly:  return "com.atrium.decode.pro.monthly"
            case .yearly:   return "com.atrium.decode.pro.yearly"
            case .lifetime: return "com.atrium.decode.lifetime"
            }
        }

        /// Fallback display when StoreKit hasn't finished loading products.
        var fallbackPrice: String {
            switch self {
            case .monthly:  return "$5.99/mo"
            case .yearly:   return "$39/yr"
            case .lifetime: return "$59 once"
            }
        }

        var note: String {
            switch self {
            case .monthly:  return "billed monthly"
            case .yearly:   return "save 45% — most pick this"
            case .lifetime: return "one and done"
            }
        }

        func price(from products: [Product]) -> String {
            guard let p = products.first(where: { $0.id == productID }) else {
                return fallbackPrice
            }
            switch self {
            case .monthly:
                return "\(p.displayPrice)/mo"
            case .yearly:
                return "\(p.displayPrice)/yr"
            case .lifetime:
                return "\(p.displayPrice) once"
            }
        }
    }

    var body: some View {
        ZStack {
            DecodeTheme.surface.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 24) {
                    hero
                    features
                    tiers
                    privacy
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 22)
                .padding(.top, 14)
            }
            .task { await app.subscriptions.loadProducts() }

            VStack {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(DecodeTheme.inkSecondary.opacity(0.6))
                    }
                    .padding(.top, 14)
                    .padding(.trailing, 14)
                }
                Spacer()
            }

            VStack {
                Spacer()
                cta
                    .padding(.horizontal, 22)
                    .padding(.bottom, 18)
                    .background(
                        LinearGradient(colors: [
                            DecodeTheme.surface.opacity(0),
                            DecodeTheme.surface,
                            DecodeTheme.surface
                        ], startPoint: .top, endPoint: .bottom)
                    )
            }
        }
    }

    private var hero: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(DecodeTheme.translation.opacity(pulse ? 0.18 : 0.06))
                    .frame(width: 140, height: 140)
                    .scaleEffect(pulse ? 1.1 : 1.0)
                Circle()
                    .fill(DecodeTheme.amber.opacity(0.18))
                    .frame(width: 100, height: 100)
                    .offset(x: 16, y: 8)
                    .blur(radius: pulse ? 8 : 12)
                Image(systemName: "text.viewfinder")
                    .font(.system(size: 44, weight: .light))
                    .foregroundStyle(DecodeTheme.ink)
            }
            .padding(.top, 16)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }

            VStack(spacing: 6) {
                Text("decode pro")
                    .font(DecodeFont.conclusion(28, weight: .semibold))
                    .foregroundStyle(DecodeTheme.ink)
                Text("read between the lines · without limits.")
                    .font(DecodeFont.ui(13))
                    .foregroundStyle(DecodeTheme.inkSecondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var features: some View {
        VStack(alignment: .leading, spacing: 12) {
            FeatureRow(icon: "infinity",
                        title: "unlimited decodes",
                        detail: "no monthly cap — decode every text that needs it.")
            FeatureRow(icon: "wand.and.stars",
                        title: "iteration mode",
                        detail: "play the next 3 turns ahead before you hit send.")
            FeatureRow(icon: "person.2.crop.square.stack",
                        title: "20+ relationship presets",
                        detail: "boss, mother-in-law, japanese client, and more.")
            FeatureRow(icon: "globe",
                        title: "multi-language",
                        detail: "decode mandarin, japanese, korean, spanish, arabic.")
            FeatureRow(icon: "mic",
                        title: "voice mode",
                        detail: "dictate the conversation instead of pasting.")
        }
        .padding(16)
        .background(DecodeTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var tiers: some View {
        VStack(spacing: 10) {
            ForEach(Tier.allCases) { tier in
                TierRow(tier: tier,
                        priceText: tier.price(from: app.subscriptions.products),
                        isSelected: selected == tier) {
                    selected = tier
                }
            }
        }
    }

    private var privacy: some View {
        VStack(spacing: 4) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 12))
                .foregroundStyle(DecodeTheme.yours)
            Text("your messages never leave the app.")
                .font(DecodeFont.ui(11, weight: .medium))
                .foregroundStyle(DecodeTheme.inkSecondary)
            Text("on-device decoding · no accounts · cancel anytime.")
                .font(DecodeFont.ui(10))
                .foregroundStyle(DecodeTheme.inkSecondary.opacity(0.7))
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.bottom, 80)
    }

    private var cta: some View {
        VStack(spacing: 6) {
            PrimaryButton(
                title: "go pro · \(selected.price(from: app.subscriptions.products))",
                isLoading: app.subscriptions.purchaseInFlight
            ) {
                Task {
                    let ok = await app.purchase(productID: selected.productID)
                    if ok { dismiss() }
                }
            }
            Button {
                Task {
                    let ok = await app.restorePurchases()
                    if ok { dismiss() }
                }
            } label: {
                Text("restore purchase")
                    .font(DecodeFont.ui(11))
                    .foregroundStyle(DecodeTheme.inkSecondary)
            }

            if let err = app.subscriptions.lastError {
                Text(err)
                    .font(DecodeFont.ui(10))
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }
        }
    }
}

private struct FeatureRow: View {
    let icon: String
    let title: String
    let detail: String
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(DecodeTheme.translation)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(DecodeFont.ui(14, weight: .semibold))
                    .foregroundStyle(DecodeTheme.ink)
                Text(detail)
                    .font(DecodeFont.ui(12))
                    .foregroundStyle(DecodeTheme.inkSecondary)
            }
        }
    }
}

private struct TierRow: View {
    let tier: PaywallView.Tier
    let priceText: String
    let isSelected: Bool
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack {
                ZStack {
                    Circle()
                        .strokeBorder(isSelected ? DecodeTheme.ink : DecodeTheme.hairlineAdaptive,
                                       lineWidth: isSelected ? 4 : 1)
                        .frame(width: 18, height: 18)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(tier.rawValue)
                        .font(DecodeFont.ui(14, weight: .semibold))
                        .foregroundStyle(DecodeTheme.ink)
                    Text(tier.note)
                        .font(DecodeFont.ui(11))
                        .foregroundStyle(DecodeTheme.inkSecondary)
                }
                Spacer()
                Text(priceText)
                    .font(DecodeFont.ui(14, weight: .semibold))
                    .foregroundStyle(DecodeTheme.ink)
            }
            .padding(14)
            .background(DecodeTheme.card)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isSelected ? DecodeTheme.ink : DecodeTheme.hairlineAdaptive.opacity(0.4),
                                   lineWidth: isSelected ? 1.5 : 0.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    PaywallView().environmentObject(AppStore())
}
