import SwiftUI

/// Three reply drafts (warmer / neutral / boundary) — copy / regenerate /
/// edit per card. Bottom note: we don't send it.
struct ReplyComposerView: View {
    @EnvironmentObject var app: AppStore
    @State private var showIteration = false
    @State private var iterationStartTone: ReplyDraft.Tone = .neutral

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                ForEach(ReplyDraft.Tone.allCases) { tone in
                    ReplyCard(tone: tone) {
                        iterationStartTone = tone
                        showIteration = true
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)

            VStack(spacing: 6) {
                Text("we won't send it. you copy and send.")
                    .font(DecodeFont.ui(11))
                    .foregroundStyle(DecodeTheme.inkSecondary)
                Text("\(formatBigNumber(ReplyEngine.distinctOutputEstimate)) possible drafts in this engine.")
                    .font(DecodeFont.ui(10))
                    .foregroundStyle(DecodeTheme.inkSecondary.opacity(0.7))
            }
            .padding(.top, 18)
            .padding(.bottom, 100)
        }
        .background(DecodeTheme.surface.ignoresSafeArea())
        .navigationTitle("reply")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(DecodeTheme.surface, for: .navigationBar)
        .navigationDestination(isPresented: $showIteration) {
            IterationView(tone: iterationStartTone)
        }
    }

    private func formatBigNumber(_ n: UInt64) -> String {
        if n >= 1_000_000_000 {
            let v = Double(n) / 1_000_000_000.0
            return String(format: "%.1fB", v)
        }
        if n >= 1_000_000 {
            let v = Double(n) / 1_000_000.0
            return String(format: "%.1fM", v)
        }
        return "\(n)"
    }
}

private struct ReplyCard: View {
    @EnvironmentObject var app: AppStore
    let tone: ReplyDraft.Tone
    var onIterate: () -> Void

    @State private var isEditing = false
    @State private var editBuffer: String = ""
    @State private var didCopy = false

    private var accent: Color {
        switch tone {
        case .warmer:   return DecodeTheme.yours
        case .neutral:  return DecodeTheme.ink
        case .boundary: return DecodeTheme.amber
        }
    }

    private var bodyText: String { app.body(for: tone) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(tone.displayName)
                    .font(DecodeFont.sectionLabel())
                    .tracking(2)
                    .foregroundStyle(accent)
                Text("· \(tone.caption)")
                    .font(DecodeFont.ui(11))
                    .foregroundStyle(DecodeTheme.inkSecondary)
                Spacer()
                if didCopy {
                    Text("copied")
                        .font(DecodeFont.ui(10, weight: .semibold))
                        .foregroundStyle(DecodeTheme.yours)
                }
            }

            Group {
                if isEditing {
                    TextEditor(text: $editBuffer)
                        .font(DecodeFont.chat(15))
                        .foregroundStyle(DecodeTheme.ink)
                        .scrollContentBackground(.hidden)
                        .frame(minHeight: 100)
                        .padding(8)
                        .background(DecodeTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                } else {
                    Text(bodyText)
                        .font(DecodeFont.chat(15))
                        .foregroundStyle(DecodeTheme.ink)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            HStack(spacing: 8) {
                Button {
                    UIPasteboard.general.string = bodyText
                    withAnimation { didCopy = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        withAnimation { didCopy = false }
                    }
                } label: {
                    Label("copy", systemImage: "doc.on.doc")
                        .font(DecodeFont.ui(12, weight: .medium))
                }

                Button {
                    if isEditing {
                        app.setEdited(tone: tone, body: editBuffer)
                    }
                    isEditing.toggle()
                    if isEditing { editBuffer = bodyText }
                } label: {
                    Label(isEditing ? "save" : "edit",
                          systemImage: isEditing ? "checkmark" : "pencil")
                        .font(DecodeFont.ui(12, weight: .medium))
                }

                Button {
                    isEditing = false
                    app.regenerate(tone: tone)
                } label: {
                    Label("regenerate", systemImage: "arrow.triangle.2.circlepath")
                        .font(DecodeFont.ui(12, weight: .medium))
                }

                Spacer()

                Button {
                    onIterate()
                } label: {
                    Label("if i send this…", systemImage: "wand.and.stars")
                        .font(DecodeFont.ui(12, weight: .medium))
                }
            }
            .buttonStyle(.bordered)
            .tint(DecodeTheme.ink)
            .controlSize(.small)
        }
        .padding(16)
        .background(DecodeTheme.card)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(accent.opacity(0.25), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(tone.displayName) reply: \(bodyText)")
    }
}

#Preview {
    let app = AppStore()
    let r = app.store.relationships[0]
    app.currentDecoded = DecodeEngine.decode("随便", relationship: r)
    app.currentDrafts = ReplyEngine.generateAll(for: "随便", relationship: r)
    return NavigationStack { ReplyComposerView() }
        .environmentObject(app)
}
