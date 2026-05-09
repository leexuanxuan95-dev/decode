import Foundation

/// "If I send this, what happens?" — predict 3 turns ahead.
///
/// We pick predicted reply / feeling / risk lines from the phrasebook
/// using the *user's draft*'s signal profile, not the original message.
/// That gives the user a reasonable read on the impact of *their* words.
enum IterationEngine {

    static func project(userDraft: String,
                        relationship: Relationship,
                        regen: Int = 0) -> IterationOutcome {
        let trimmed = userDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        let signals = SignalDetector.detect(trimmed, relationship: relationship.role)

        var rng = SeededRNG(strings: [trimmed,
                                       relationship.role.rawValue,
                                       "iterate"],
                            ints: [regen])

        let reply = predictReply(signals: signals, role: relationship.role, rng: &rng)
        let feeling = predictFeeling(signals: signals, role: relationship.role, rng: &rng)
        let risk = predictRisk(signals: signals, role: relationship.role, rng: &rng)

        return IterationOutcome(
            userDraft: trimmed,
            predictedReply: reply,
            predictedFeeling: feeling,
            risk: risk
        )
    }

    private static func predictReply(signals: MessageSignals,
                                     role: Relationship.Role,
                                     rng: inout SeededRNG) -> String {
        var pool = Phrasebook.predictedReply
        if signals.anger > 0.5 || signals.passiveAggression > 0.4 {
            pool = ["wow. okay.",
                    "you always do this.",
                    "I see. So that's how it is.",
                    "fine.",
                    "if you say so."]
        } else if signals.warmth > 0.4 || signals.apologizes {
            pool = ["thank you for saying that.",
                    "I needed to hear that.",
                    "I love you.",
                    "I appreciate you.",
                    "okay. let's talk tomorrow.",
                    "I'm glad you said it."]
        } else if signals.threatens || signals.allCaps {
            pool = ["I'm going to step away.",
                    "I can't do this over text.",
                    "let's pause this.",
                    "this isn't going anywhere good — let's stop.",
                    "okay. I'm out for tonight."]
        } else if role.power == .authority && signals.length < 30 {
            pool = ["noted.",
                    "thanks.",
                    "let's discuss tomorrow.",
                    "got it. moving on.",
                    "understood."]
        }
        return rng.pick(pool)
    }

    private static func predictFeeling(signals: MessageSignals,
                                       role: Relationship.Role,
                                       rng: inout SeededRNG) -> String {
        var pool = Phrasebook.predictedFeeling
        if signals.warmth > 0.4 || signals.apologizes {
            pool = ["softer.",
                    "more loved.",
                    "respected.",
                    "calmer.",
                    "closer to you."]
        } else if signals.anger > 0.5 {
            pool = ["shut down.",
                    "smaller.",
                    "embarrassed.",
                    "defensive.",
                    "alone in this."]
        } else if signals.passiveAggression > 0.4 {
            pool = ["annoyed but heard.",
                    "tired.",
                    "still defensive but less alone.",
                    "vindicated."]
        }
        return rng.pick(pool)
    }

    private static func predictRisk(signals: MessageSignals,
                                    role: Relationship.Role,
                                    rng: inout SeededRNG) -> String {
        var pool = Phrasebook.riskLines
        if role.culture == .chinese && signals.length > 100 {
            pool = ["may read as a lecture — long messages from kids land that way.",
                    "may be screenshotted to a sibling.",
                    "the love in here is doing a lot of work — they may only see the boundary."]
        } else if role.power == .authority && (signals.anger > 0.4 || signals.allCaps) {
            pool = ["may be received as escalation, not feedback.",
                    "could harden their position.",
                    "may end up in writing and forwarded — assume permanence."]
        } else if signals.length < 8 {
            pool = ["too short to land — they may read silence into it.",
                    "could come across as cold.",
                    "may invite a flurry of follow-ups."]
        } else if signals.warmth > 0.5 && role.intimacy == .partner {
            pool = ["minimal — this is well-calibrated.",
                    "the only risk is they wait for the other shoe.",
                    "low. say it."]
        }
        return rng.pick(pool)
    }
}
