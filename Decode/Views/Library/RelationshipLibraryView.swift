import SwiftUI

/// List of saved relationship presets — tap to view local message history,
/// "forget" to wipe.
struct RelationshipLibraryView: View {
    @EnvironmentObject var app: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var showAdd = false
    @State private var deletingId: UUID?
    @State private var showConfirmDelete = false

    /// DEBUG: open the "add relationship" sheet on first appear.
    var autoOpenAddSheet: Bool = false
    /// DEBUG: open the "forget" confirm alert on first appear (targets the
    /// first relationship). For screenshot mode.
    var autoOpenForgetAlert: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                header

                ForEach(app.store.relationships) { r in
                    RelationshipCard(relationship: r,
                                      historyCount: app.store.history(for: r.id).count) {
                        deletingId = r.id
                        showConfirmDelete = true
                    }
                }

                Button {
                    showAdd = true
                } label: {
                    HStack {
                        Image(systemName: "plus.circle")
                        Text("add another relationship")
                    }
                    .font(DecodeFont.ui(14, weight: .medium))
                    .foregroundStyle(DecodeTheme.ink)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(DecodeTheme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)

                Text("everything in this library lives only on this device.")
                    .font(DecodeFont.ui(11))
                    .foregroundStyle(DecodeTheme.inkSecondary)
                    .padding(.horizontal, 4)
                    .padding(.top, 6)

                Spacer(minLength: 60)
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
        }
        .background(DecodeTheme.surface.ignoresSafeArea())
        .navigationTitle("library")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(DecodeTheme.surface, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("done") { dismiss() }
                    .font(DecodeFont.ui(13, weight: .medium))
                    .foregroundStyle(DecodeTheme.ink)
            }
        }
        .sheet(isPresented: $showAdd) {
            AddRelationshipSheet()
        }
        .alert("forget this profile?",
               isPresented: $showConfirmDelete,
               presenting: deletingId) { id in
            Button("forget", role: .destructive) {
                app.store.forget(id)
                if app.selectedRelationshipId == id {
                    app.selectedRelationshipId = app.store.relationships.first?.id
                }
            }
            Button("cancel", role: .cancel) { }
        } message: { _ in
            Text("we'll wipe this relationship and its decoded history. this can't be undone.")
        }
        .onAppear {
            if autoOpenAddSheet { showAdd = true }
            if autoOpenForgetAlert,
               let id = app.store.relationships.first?.id {
                deletingId = id
                showConfirmDelete = true
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("your library.")
                .font(DecodeFont.conclusion(24, weight: .semibold))
                .foregroundStyle(DecodeTheme.ink)
            Text("the more you use a profile, the more decode learns its tells.")
                .font(DecodeFont.ui(12))
                .foregroundStyle(DecodeTheme.inkSecondary)
        }
    }
}

private struct RelationshipCard: View {
    @EnvironmentObject var app: AppStore
    let relationship: Relationship
    let historyCount: Int
    var onForget: () -> Void

    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(relationship.label)
                        .font(DecodeFont.ui(15, weight: .semibold))
                        .foregroundStyle(DecodeTheme.ink)
                    if !relationship.learnedSummary.isEmpty {
                        Text(relationship.learnedSummary)
                            .font(DecodeFont.ui(12))
                            .foregroundStyle(DecodeTheme.inkSecondary)
                            .lineLimit(2)
                    } else {
                        Text("\(historyCount) decoded · \(relationship.role.culture.rawValue) · \(relationship.role.power.rawValue)")
                            .font(DecodeFont.ui(11))
                            .foregroundStyle(DecodeTheme.inkSecondary)
                    }
                }
                Spacer()

                Button {
                    onForget()
                } label: {
                    Text("forget")
                        .font(DecodeFont.ui(11, weight: .medium))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(DecodeTheme.surface)
                        .foregroundStyle(DecodeTheme.ink)
                        .overlay(
                            Capsule().strokeBorder(DecodeTheme.hairlineAdaptive.opacity(0.5),
                                                    lineWidth: 0.5)
                        )
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            if historyCount > 0 {
                Button {
                    withAnimation(.snappy) { expanded.toggle() }
                } label: {
                    HStack {
                        Text(expanded ? "hide history" : "view \(historyCount) decoded message\(historyCount == 1 ? "" : "s")")
                            .font(DecodeFont.ui(11, weight: .medium))
                        Image(systemName: expanded ? "chevron.up" : "chevron.down")
                            .font(.system(size: 9))
                    }
                    .foregroundStyle(DecodeTheme.inkSecondary)
                }
                .buttonStyle(.plain)

                if expanded {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(app.store.history(for: relationship.id).prefix(8)) { d in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(d.original)
                                    .font(DecodeFont.chat(12))
                                    .foregroundStyle(DecodeTheme.ink)
                                    .lineLimit(2)
                                Text("→ \(d.needLine)")
                                    .font(DecodeFont.ui(10))
                                    .foregroundStyle(DecodeTheme.inkSecondary)
                            }
                            .padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(DecodeTheme.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                    .padding(.top, 4)
                }
            }
        }
        .padding(14)
        .background(DecodeTheme.card)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(DecodeTheme.hairlineAdaptive.opacity(0.4), lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

private struct AddRelationshipSheet: View {
    @EnvironmentObject var app: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var label: String = ""
    @State private var role: Relationship.Role = .friend

    var body: some View {
        NavigationStack {
            Form {
                Section("label") {
                    TextField("e.g. \"mom\" or \"sam (mgr)\"", text: $label)
                }
                Section("role preset") {
                    Picker("role", selection: $role) {
                        ForEach(Relationship.Role.allCases) { r in
                            Text(r.defaultLabel).tag(r)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
            }
            .navigationTitle("add relationship")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("add") {
                        let trimmed = label.trimmingCharacters(in: .whitespacesAndNewlines)
                        let newR = Relationship(role: role,
                                                 label: trimmed.isEmpty ? role.defaultLabel : trimmed)
                        app.store.upsert(newR)
                        app.selectedRelationshipId = newR.id
                        dismiss()
                    }
                    .disabled(false)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { RelationshipLibraryView() }
        .environmentObject(AppStore())
}
