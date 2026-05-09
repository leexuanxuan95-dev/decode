import SwiftUI

/// Top of the funnel — paste/screenshot intake + relationship preset chips
/// + decode CTA.
struct InputView: View {
    @EnvironmentObject var app: AppStore
    @State private var draft: String = ""
    @State private var showLibrary = false
    @State private var showPaywall = false
    @State private var showSettings = false
    @State private var showDecode = false
    @FocusState private var editorFocused: Bool

    var body: some View {
        ZStack {
            DecodeTheme.surface.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header

                    pasteArea

                    presetChips

                    Spacer(minLength: 8)

                    quotaLine
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 120)
            }

            VStack {
                Spacer()
                decodeButton
                    .padding(.horizontal, 20)
                    .padding(.bottom, 18)
                    .background(
                        LinearGradient(colors: [
                            DecodeTheme.surface.opacity(0),
                            DecodeTheme.surface,
                            DecodeTheme.surface
                        ], startPoint: .top, endPoint: .bottom)
                    )
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { showSettings = true } label: {
                    Image(systemName: "gearshape")
                        .foregroundStyle(DecodeTheme.ink)
                }
                .accessibilityLabel("settings")
            }
            ToolbarItem(placement: .principal) {
                Text("decode")
                    .font(DecodeFont.conclusion(17, weight: .semibold))
                    .foregroundStyle(DecodeTheme.ink)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button { showLibrary = true } label: {
                    Image(systemName: "books.vertical")
                        .foregroundStyle(DecodeTheme.ink)
                }
                .accessibilityLabel("relationship library")
            }
        }
        .toolbarBackground(DecodeTheme.surface, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .sheet(isPresented: $showLibrary) {
            NavigationStack { RelationshipLibraryView() }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
        .sheet(isPresented: $showSettings) {
            NavigationStack { SettingsView() }
        }
        .navigationDestination(isPresented: $showDecode) {
            DecodedView()
        }
    }

    // MARK: - Subviews

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("tell me what they meant.")
                .font(DecodeFont.conclusion(28, weight: .semibold))
                .foregroundStyle(DecodeTheme.ink)
            Text("paste a text from your mom · boss · partner. we'll read between the lines.")
                .font(DecodeFont.ui(13))
                .foregroundStyle(DecodeTheme.inkSecondary)
        }
    }

    private var pasteArea: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 16)
                .fill(DecodeTheme.card)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(DecodeTheme.hairlineAdaptive.opacity(0.5),
                                       lineWidth: 0.5)
                )

            VStack(alignment: .leading, spacing: 10) {
                TextEditor(text: $draft)
                    .focused($editorFocused)
                    .font(DecodeFont.chat(16))
                    .foregroundStyle(DecodeTheme.ink)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 140)
                    .overlay(alignment: .topLeading) {
                        if draft.isEmpty {
                            Text("paste their message here…")
                                .font(DecodeFont.chat(16))
                                .foregroundStyle(DecodeTheme.inkSecondary.opacity(0.7))
                                .padding(.top, 8)
                                .padding(.leading, 6)
                                .allowsHitTesting(false)
                        }
                    }

                HStack(spacing: 8) {
                    GhostButton(title: "paste", systemImage: "doc.on.clipboard") {
                        if let s = UIPasteboard.general.string {
                            draft = s
                            editorFocused = false
                        }
                    }
                    GhostButton(title: "clear", systemImage: "xmark.circle") {
                        draft = ""
                    }
                    Spacer()
                    Text("\(draft.count)")
                        .font(DecodeFont.ui(11))
                        .foregroundStyle(DecodeTheme.inkSecondary)
                }
            }
            .padding(14)
        }
        .frame(minHeight: 200)
    }

    private var presetChips: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "WHO SENT IT", accent: DecodeTheme.ink)
                .padding(.leading, 4)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(app.store.relationships) { r in
                        PresetChip(label: r.label,
                                   isSelected: app.selectedRelationshipId == r.id) {
                            app.selectedRelationshipId = r.id
                        }
                    }
                    Button {
                        showLibrary = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 13, weight: .semibold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(DecodeTheme.card)
                            .foregroundStyle(DecodeTheme.ink)
                            .overlay(
                                Capsule().strokeBorder(
                                    DecodeTheme.hairlineAdaptive.opacity(0.5),
                                    lineWidth: 0.5
                                )
                            )
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 4)
            }
        }
    }

    private var quotaLine: some View {
        HStack(spacing: 8) {
            Image(systemName: "lock.shield")
                .font(.system(size: 11))
            Text(app.decodesRemainingCopy)
                .font(DecodeFont.ui(11))
        }
        .foregroundStyle(DecodeTheme.inkSecondary)
        .padding(.horizontal, 4)
    }

    private var decodeButton: some View {
        PrimaryButton(title: "decode") {
            editorFocused = false
            let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return }
            if !app.canDecode { showPaywall = true; return }
            app.decode(message: trimmed)
            showDecode = true
        }
        .opacity(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.4 : 1)
        .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }
}

#Preview {
    NavigationStack { InputView() }
        .environmentObject(AppStore())
}
