import Foundation

/// The 3-layer decoded result for a pasted/screen-shotted message.
struct DecodedMessage: Codable, Hashable, Identifiable {
    let id: UUID
    let createdAt: Date
    let original: String
    let relationshipId: UUID

    /// Plain echo of the user's input — the "WHAT THEY SAID" panel.
    let saidLine: String
    /// Subtext interpretation — the "WHAT THEY MEANT" panel. Multi-line OK.
    let meantLines: [SubtextNote]
    /// Single-line summary — the "WHAT THEY NEED" panel.
    let needLine: String

    init(id: UUID = UUID(),
         createdAt: Date = Date(),
         original: String,
         relationshipId: UUID,
         saidLine: String,
         meantLines: [SubtextNote],
         needLine: String) {
        self.id = id
        self.createdAt = createdAt
        self.original = original
        self.relationshipId = relationshipId
        self.saidLine = saidLine
        self.meantLines = meantLines
        self.needLine = needLine
    }
}

/// A single annotated subtext note. `highlight` is the substring of the
/// original message we attach amber emphasis to in the UI.
struct SubtextNote: Codable, Hashable, Identifiable {
    var id: String { highlight + "·" + interpretation }
    let highlight: String
    let interpretation: String
}
