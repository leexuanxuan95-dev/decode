import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var app: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var confirmWipe = false
    @State private var showPaywall = false

    var body: some View {
        Form {
            Section {
                HStack {
                    Image(systemName: app.isPro ? "crown.fill" : "crown")
                        .foregroundStyle(app.isPro ? DecodeTheme.amber : DecodeTheme.inkSecondary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(app.isPro ? "Pro" : "Free")
                            .font(DecodeFont.ui(14, weight: .semibold))
                        Text(app.decodesRemainingCopy)
                            .font(DecodeFont.ui(11))
                            .foregroundStyle(DecodeTheme.inkSecondary)
                    }
                    Spacer()
                    if !app.isPro {
                        Button("upgrade") { showPaywall = true }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                    }
                }
            } header: {
                Text("subscription")
            }

            Section {
                Button(role: .destructive) {
                    confirmWipe = true
                } label: {
                    Label("forget everything", systemImage: "trash")
                }
                Button {
                    app.resetMonthlyQuota()
                } label: {
                    Label("reset monthly quota", systemImage: "arrow.clockwise")
                }
            } header: {
                Text("privacy")
            } footer: {
                Text("\"forget everything\" wipes all relationships and decoded history from this device. there is no backup.")
            }

            Section {
                LabeledContent("engine variants") {
                    Text(formatBig(ReplyEngine.distinctOutputEstimate))
                }
                LabeledContent("cultural cues") {
                    Text("\(SignalDetector.cues.count)")
                }
                LabeledContent("relationships") {
                    Text("\(app.store.relationships.count)")
                }
                LabeledContent("decoded total") {
                    Text("\(app.store.historyByRelationship.values.reduce(0) { $0 + $1.count })")
                }
            } header: {
                Text("engine")
            } footer: {
                Text("decode runs entirely on-device. no LLM calls. no servers. no analytics.")
            }

            Section {
                Link("concept doc", destination: URL(string: "https://www.atrium.com")!)
                Link("ui doc", destination: URL(string: "https://www.atrium.com")!)
            } header: {
                Text("about")
            }
        }
        .navigationTitle("settings")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("done") { dismiss() }
            }
        }
        .alert("forget everything?",
               isPresented: $confirmWipe) {
            Button("forget", role: .destructive) {
                app.store.wipeAll()
            }
            Button("cancel", role: .cancel) { }
        } message: {
            Text("this wipes all relationships and decoded history. there is no undo.")
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }

    private func formatBig(_ n: UInt64) -> String {
        if n >= 1_000_000_000 {
            return String(format: "%.1fB", Double(n) / 1_000_000_000.0)
        }
        if n >= 1_000_000 {
            return String(format: "%.1fM", Double(n) / 1_000_000.0)
        }
        return "\(n)"
    }
}

#Preview {
    NavigationStack { SettingsView() }
        .environmentObject(AppStore())
}
