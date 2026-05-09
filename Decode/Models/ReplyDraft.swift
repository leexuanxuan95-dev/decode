import Foundation

/// One of three reply drafts: WARMER, NEUTRAL, BOUNDARY.
struct ReplyDraft: Codable, Hashable, Identifiable {
    enum Tone: String, Codable, CaseIterable, Identifiable {
        case warmer, neutral, boundary

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .warmer:   return "WARMER"
            case .neutral:  return "NEUTRAL"
            case .boundary: return "BOUNDARY"
            }
        }

        var caption: String {
            switch self {
            case .warmer:   return "soft, emotional"
            case .neutral:  return "professional"
            case .boundary: return "firm but respectful"
            }
        }
    }

    let id: UUID
    let tone: Tone
    let body: String
    let regenerationCount: Int

    init(id: UUID = UUID(), tone: Tone, body: String, regenerationCount: Int = 0) {
        self.id = id
        self.tone = tone
        self.body = body
        self.regenerationCount = regenerationCount
    }
}

/// Result of "if I send this, what happens next?" — three turns ahead.
struct IterationOutcome: Codable, Hashable, Identifiable {
    let id: UUID
    let userDraft: String
    /// Predicted reply from the other side.
    let predictedReply: String
    /// One-line read of how they'd feel.
    let predictedFeeling: String
    /// One-line warning of the dominant downside risk.
    let risk: String

    init(id: UUID = UUID(),
         userDraft: String,
         predictedReply: String,
         predictedFeeling: String,
         risk: String) {
        self.id = id
        self.userDraft = userDraft
        self.predictedReply = predictedReply
        self.predictedFeeling = predictedFeeling
        self.risk = risk
    }
}
