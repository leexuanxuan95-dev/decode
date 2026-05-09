import SwiftUI

/// The 3-section vertical decoded view.
struct DecodedView: View {
    @EnvironmentObject var app: AppStore
    @State private var showReply = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if let d = app.currentDecoded {
                    saidCard(d)
                    meantCard(d)
                    needCard(d)
                } else {
                    Text("no message decoded yet.")
                        .font(DecodeFont.chat(15))
                        .foregroundStyle(DecodeTheme.inkSecondary)
                        .padding(.top, 60)
                }

                Spacer(minLength: 80)
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
        }
        .background(DecodeTheme.surface.ignoresSafeArea())
        .navigationTitle("decoded")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("share") { share() }
                    .font(DecodeFont.ui(13, weight: .medium))
                    .foregroundStyle(DecodeTheme.ink)
            }
        }
        .toolbarBackground(DecodeTheme.surface, for: .navigationBar)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "now write back") {
                showReply = true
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
        .navigationDestination(isPresented: $showReply) {
            ReplyComposerView()
        }
    }

    // MARK: - Sections

    private func saidCard(_ d: DecodedMessage) -> some View {
        SectionCard(label: "WHAT THEY SAID", accent: DecodeTheme.translation) {
            TheirBubble(text: d.saidLine,
                         highlights: d.meantLines.map { $0.highlight })
        }
    }

    private func meantCard(_ d: DecodedMessage) -> some View {
        SectionCard(label: "WHAT THEY MEANT", accent: DecodeTheme.amber) {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(d.meantLines) { note in
                    MeantRow(note: note)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel(
                            "highlighted phrase \(note.highlight). \(note.interpretation)"
                        )
                }
            }
        }
        .accessibilityHint("subtext interpretation of the highlighted phrases")
    }

    private func needCard(_ d: DecodedMessage) -> some View {
        SectionCard(label: "WHAT THEY NEED", accent: DecodeTheme.yours) {
            Text(d.needLine)
                .font(DecodeFont.conclusion(20, weight: .semibold))
                .foregroundStyle(DecodeTheme.ink)
                .multilineTextAlignment(.leading)
        }
    }

    private func share() {
        guard let d = app.currentDecoded else { return }
        let text = """
        decoded:
        — \(d.saidLine)
        — \(d.meantLines.map { $0.interpretation }.joined(separator: "\n— "))
        — they need: \(d.needLine)
        """
        UIPasteboard.general.string = text
    }
}

private struct MeantRow: View {
    let note: SubtextNote
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Image(systemName: "highlighter")
                    .font(.system(size: 10))
                    .foregroundStyle(DecodeTheme.amber)
                Text("\"\(note.highlight)\"")
                    .font(DecodeFont.chat(13, weight: .medium))
                    .foregroundStyle(DecodeTheme.inkSecondary)
            }
            MarginNote(text: note.interpretation)
        }
    }
}

#Preview {
    let app = AppStore()
    let r = app.store.relationships[0]
    app.currentDecoded = DecodeEngine.decode("随便", relationship: r)
    return NavigationStack { DecodedView() }
        .environmentObject(app)
}
