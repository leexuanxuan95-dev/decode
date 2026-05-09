import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var app: AppStore
    @State private var page: Int

    init(initialPage: Int = 0) {
        self._page = State(initialValue: max(0, min(2, initialPage)))
    }

    var body: some View {
        ZStack {
            DecodeTheme.surface.ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer(minLength: 32)

                TabView(selection: $page) {
                    OnboardSlide1().tag(0)
                    OnboardSlide2().tag(1)
                    OnboardSlide3().tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(maxHeight: .infinity)

                pageDots
                    .padding(.bottom, 24)

                Button {
                    if page < 2 {
                        withAnimation { page += 1 }
                    } else {
                        withAnimation { app.hasSeenOnboarding = true }
                    }
                } label: {
                    Text(page < 2 ? "next" : "paste your first one")
                        .font(DecodeFont.ui(15, weight: .semibold))
                        .tracking(0.5)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(DecodeTheme.ink)
                        .foregroundStyle(DecodeTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)

                if page < 2 {
                    Button("skip") {
                        withAnimation { app.hasSeenOnboarding = true }
                    }
                    .font(DecodeFont.ui(13))
                    .foregroundStyle(DecodeTheme.inkSecondary)
                    .padding(.bottom, 16)
                }
            }
        }
    }

    private var pageDots: some View {
        HStack(spacing: 6) {
            ForEach(0..<3) { i in
                Capsule()
                    .fill(i == page ? DecodeTheme.ink : DecodeTheme.hairlineAdaptive.opacity(0.5))
                    .frame(width: i == page ? 22 : 6, height: 6)
                    .animation(.spring(duration: 0.3), value: page)
            }
        }
    }
}

private struct OnboardSlide1: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            TheirBubble(text: "随便", highlights: [])
                .padding(.horizontal, 24)
            Text("they said one thing.")
                .font(DecodeFont.conclusion(28, weight: .semibold))
                .foregroundStyle(DecodeTheme.ink)
                .padding(.horizontal, 24)
            Spacer()
        }
    }
}

private struct OnboardSlide2: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            TheirBubble(text: "随便", highlights: ["随便"])
                .padding(.horizontal, 24)
            MarginNote(text: "when she said \"随便\", she meant \"i'm tired and want you to choose\".")
                .padding(.horizontal, 24)
            Text("they meant another.")
                .font(DecodeFont.conclusion(28, weight: .semibold))
                .foregroundStyle(DecodeTheme.ink)
                .padding(.horizontal, 24)
            Spacer()
        }
    }
}

private struct OnboardSlide3: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Spacer()
            VStack(spacing: 10) {
                ReplyMiniCard(label: "WARMER", text: "okay mom — i hear you. i'll pick. love you.", accent: DecodeTheme.yours)
                ReplyMiniCard(label: "NEUTRAL", text: "got it — i'll choose. anything you'd prefer to avoid?", accent: DecodeTheme.ink)
                ReplyMiniCard(label: "BOUNDARY", text: "i'll decide. let's not go in circles on this one.", accent: DecodeTheme.amber)
            }
            .padding(.horizontal, 24)

            Text("we'll translate both ways.")
                .font(DecodeFont.conclusion(28, weight: .semibold))
                .foregroundStyle(DecodeTheme.ink)
                .padding(.horizontal, 24)
            Spacer()
        }
    }
}

private struct ReplyMiniCard: View {
    let label: String
    let text: String
    let accent: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(DecodeFont.sectionLabel())
                .tracking(2)
                .foregroundStyle(accent)
            Text(text)
                .font(DecodeFont.chat(14))
                .foregroundStyle(DecodeTheme.ink)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(DecodeTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(DecodeTheme.hairlineAdaptive.opacity(0.4), lineWidth: 0.5)
        )
    }
}

#Preview {
    OnboardingView().environmentObject(AppStore())
}
