import SwiftUI

/// Iteration mode — "if I send this, what happens?"
struct IterationView: View {
    @EnvironmentObject var app: AppStore
    let tone: ReplyDraft.Tone
    /// DEBUG: when true, kick off the projection on first appear so we
    /// can screenshot the populated outcome panel without a tap.
    var autoRunOnAppear: Bool = false

    @State private var draft: String = ""
    @State private var outcome: IterationOutcome?
    @State private var regen: Int = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header

                editor

                if let o = outcome {
                    outcomePanel(o)
                } else {
                    placeholder
                }

                Spacer(minLength: 60)
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
        }
        .background(DecodeTheme.surface.ignoresSafeArea())
        .navigationTitle("iterate")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(DecodeTheme.surface, for: .navigationBar)
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 10) {
                if outcome != nil {
                    GhostButton(title: "again", systemImage: "arrow.triangle.2.circlepath") {
                        regen += 1
                        runProjection()
                    }
                }
                PrimaryButton(title: outcome == nil ? "play 3 turns ahead" : "re-run") {
                    runProjection()
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 14)
            .background(
                LinearGradient(colors: [
                    DecodeTheme.surface.opacity(0),
                    DecodeTheme.surface,
                    DecodeTheme.surface
                ], startPoint: .top, endPoint: .bottom)
            )
        }
        .onAppear {
            if draft.isEmpty {
                draft = app.body(for: tone)
            }
            if autoRunOnAppear, outcome == nil {
                runProjection()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("if i send this…")
                .font(DecodeFont.conclusion(24, weight: .semibold))
                .foregroundStyle(DecodeTheme.ink)
            Text("we'll project the next 3 turns of the conversation.")
                .font(DecodeFont.ui(13))
                .foregroundStyle(DecodeTheme.inkSecondary)
        }
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(text: "YOUR DRAFT", accent: DecodeTheme.ink)
            TextEditor(text: $draft)
                .font(DecodeFont.chat(15))
                .foregroundStyle(DecodeTheme.ink)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 120)
                .padding(12)
                .background(DecodeTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(DecodeTheme.hairlineAdaptive.opacity(0.4),
                                       lineWidth: 0.5)
                )
        }
    }

    private var placeholder: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("type your draft above, then tap “play 3 turns ahead.”")
                .font(DecodeFont.ui(12))
                .foregroundStyle(DecodeTheme.inkSecondary)
        }
        .padding(.top, 12)
    }

    private func outcomePanel(_ o: IterationOutcome) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionCard(label: "THEY WOULD PROBABLY REPLY",
                        accent: DecodeTheme.translation) {
                TheirBubble(text: o.predictedReply)
            }
            SectionCard(label: "THEY WOULD FEEL", accent: DecodeTheme.amber) {
                Text(o.predictedFeeling)
                    .font(DecodeFont.conclusion(17, weight: .semibold))
                    .foregroundStyle(DecodeTheme.ink)
            }
            SectionCard(label: "RISK", accent: DecodeTheme.yours) {
                Text(o.risk)
                    .font(DecodeFont.chat(14))
                    .foregroundStyle(DecodeTheme.ink)
                    .multilineTextAlignment(.leading)
            }
        }
    }

    private func runProjection() {
        guard let id = app.selectedRelationshipId,
              let r = app.store.relationships.first(where: { $0.id == id })
        else { return }
        outcome = IterationEngine.project(userDraft: draft,
                                           relationship: r,
                                           regen: regen)
    }
}

#Preview {
    let app = AppStore()
    let r = app.store.relationships[0]
    app.currentDecoded = DecodeEngine.decode("随便", relationship: r)
    app.currentDrafts = ReplyEngine.generateAll(for: "随便", relationship: r)
    return NavigationStack { IterationView(tone: .neutral) }
        .environmentObject(app)
}
