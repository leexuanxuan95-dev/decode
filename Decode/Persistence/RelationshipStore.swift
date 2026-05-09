import Foundation
import Combine

/// Persists the user's relationship presets + per-relationship message
/// history. JSON-on-disk under Application Support — no iCloud, no
/// SwiftData. Privacy-first per CONCEPT.md ("texts stay on-device").
///
/// Not @MainActor: it needs to be constructible from AppStore's default
/// init-parameter expression, which is evaluated in a non-isolated
/// context. All callers in practice are SwiftUI views (already on main).
final class RelationshipStore: ObservableObject {
    @Published private(set) var relationships: [Relationship]
    @Published private(set) var historyByRelationship: [UUID: [DecodedMessage]]

    private let fileURL: URL

    init(filename: String = "decode-store.json") {
        let appSupport = (try? FileManager.default.url(for: .applicationSupportDirectory,
                                                        in: .userDomainMask,
                                                        appropriateFor: nil,
                                                        create: true))
            ?? FileManager.default.temporaryDirectory
        self.fileURL = appSupport.appendingPathComponent(filename)

        if let data = try? Data(contentsOf: fileURL),
           let decoded = try? JSONDecoder.decodeStore(data) {
            self.relationships = decoded.relationships
            self.historyByRelationship = decoded.history
        } else {
            self.relationships = Relationship.defaults
            self.historyByRelationship = [:]
        }
    }

    // MARK: - Mutations

    func upsert(_ r: Relationship) {
        if let idx = relationships.firstIndex(where: { $0.id == r.id }) {
            relationships[idx] = r
        } else {
            relationships.append(r)
        }
        save()
    }

    func touchLastUsed(_ id: UUID) {
        if let idx = relationships.firstIndex(where: { $0.id == id }) {
            relationships[idx].lastUsedAt = Date()
            save()
        }
    }

    /// Wipes a relationship + its decoded history. Irreversible.
    func forget(_ id: UUID) {
        relationships.removeAll(where: { $0.id == id })
        historyByRelationship.removeValue(forKey: id)
        save()
    }

    func append(decoded: DecodedMessage) {
        var list = historyByRelationship[decoded.relationshipId, default: []]
        list.insert(decoded, at: 0)
        if list.count > 100 { list = Array(list.prefix(100)) }
        historyByRelationship[decoded.relationshipId] = list
        save()
    }

    func history(for relationshipId: UUID) -> [DecodedMessage] {
        historyByRelationship[relationshipId] ?? []
    }

    /// Update the auto-built "learned summary" line shown on the library card.
    func updateLearnedSummary(_ id: UUID, summary: String) {
        guard let idx = relationships.firstIndex(where: { $0.id == id }) else { return }
        relationships[idx].learnedSummary = summary
        save()
    }

    /// Clear all data — used by Settings → "forget everything".
    func wipeAll() {
        relationships = Relationship.defaults
        historyByRelationship = [:]
        save()
    }

    // MARK: - Persistence

    fileprivate struct Envelope: Codable {
        let relationships: [Relationship]
        let history: [UUID: [DecodedMessage]]
    }

    private func save() {
        let env = Envelope(relationships: relationships,
                            history: historyByRelationship)
        guard let data = try? JSONEncoder.encodeStore(env) else { return }
        try? data.write(to: fileURL, options: [.atomic])
    }
}

private extension JSONEncoder {
    static func encodeStore(_ env: RelationshipStore.Envelope) throws -> Data {
        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        enc.outputFormatting = [.sortedKeys]
        return try enc.encode(env)
    }
}

private extension JSONDecoder {
    static func decodeStore(_ data: Data) throws -> (relationships: [Relationship],
                                                      history: [UUID: [DecodedMessage]]) {
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        let env = try dec.decode(RelationshipStore.Envelope.self, from: data)
        return (env.relationships, env.history)
    }
}
