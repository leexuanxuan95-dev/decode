import Foundation

/// Top-level decoder. Pure function: given a message + relationship,
/// produce the 3-layer DecodedMessage.
enum DecodeEngine {

    /// Returns a DecodedMessage. Deterministic for a given (message, role).
    static func decode(_ raw: String,
                       relationship: Relationship,
                       regen: Int = 0) -> DecodedMessage {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let signals = SignalDetector.detect(trimmed, relationship: relationship.role)
        var rng = SeededRNG(strings: [trimmed, relationship.role.rawValue, "decode"],
                            ints: [regen])

        let said = makeSaidLine(trimmed)
        let meant = makeMeantNotes(trimmed: trimmed,
                                    signals: signals,
                                    role: relationship.role,
                                    rng: &rng)
        let need = makeNeedLine(signals: signals,
                                 role: relationship.role,
                                 rng: &rng)

        return DecodedMessage(
            original: trimmed,
            relationshipId: relationship.id,
            saidLine: said,
            meantLines: meant,
            needLine: need
        )
    }

    // MARK: - Said

    private static func makeSaidLine(_ trimmed: String) -> String {
        // We just echo with quotes — the panel renders it as a chat bubble.
        return trimmed.isEmpty ? "(empty message)" : trimmed
    }

    // MARK: - Meant

    private static func makeMeantNotes(trimmed: String,
                                       signals: MessageSignals,
                                       role: Relationship.Role,
                                       rng: inout SeededRNG) -> [SubtextNote] {
        var notes: [SubtextNote] = []

        // 1. Cultural cues take priority — they're the highest-confidence reads.
        for cue in signals.culturalHits.prefix(3) {
            let connector = rng.pick(Phrasebook.meantConnectors)
            let interp = "\(connector) \(cue.interpretation)."
            notes.append(SubtextNote(
                highlight: cue.phrase,
                interpretation: interp
            ))
        }

        // 2. Affect-based reads.
        if signals.coldness >= 0.4 || (signals.length <= 4 && signals.endsWithDot) {
            let span = highlightSpan(in: trimmed, fallback: trimmed)
            notes.append(SubtextNote(
                highlight: span,
                interpretation: "the brevity is the message — they're using small words to carry a big feeling."
            ))
        }
        if signals.passiveAggression >= 0.4 {
            notes.append(SubtextNote(
                highlight: highlightSpan(in: trimmed,
                                          contains: SignalDetector.paLex,
                                          fallback: trimmed),
                interpretation: "the polite framing is doing real work — there's frustration just under it."
            ))
        }
        if signals.guiltTrip >= 0.4 {
            notes.append(SubtextNote(
                highlight: highlightSpan(in: trimmed,
                                          contains: SignalDetector.guiltLex,
                                          fallback: trimmed),
                interpretation: "this is a bid for compliance dressed as care — read both layers."
            ))
        }
        if signals.anxiety >= 0.4 || signals.seeksReassurance {
            notes.append(SubtextNote(
                highlight: highlightSpan(in: trimmed,
                                          contains: SignalDetector.reassureLex + SignalDetector.anxietyLex,
                                          fallback: trimmed),
                interpretation: "they're not actually asking the literal question — they want reassurance."
            ))
        }
        if signals.anger >= 0.5 || signals.allCaps {
            notes.append(SubtextNote(
                highlight: trimmed,
                interpretation: "this is real anger — don't try to debate the words, address the heat first."
            ))
        }
        if signals.warmth >= 0.4 {
            notes.append(SubtextNote(
                highlight: highlightSpan(in: trimmed,
                                          contains: SignalDetector.warmthLex,
                                          fallback: trimmed),
                interpretation: "this is a love note — the request inside it is small, the affection isn't."
            ))
        }
        if signals.checksIn && notes.isEmpty {
            notes.append(SubtextNote(
                highlight: trimmed,
                interpretation: "this isn't a logistics question. it's a way of saying \"I'm thinking about you\"."
            ))
        }
        if signals.urgency >= 0.4 && !signals.assignsBlame {
            notes.append(SubtextNote(
                highlight: highlightSpan(in: trimmed,
                                          contains: SignalDetector.urgencyLex,
                                          fallback: trimmed),
                interpretation: "the urgency is theirs, not necessarily yours — confirm the actual deadline."
            ))
        }
        if signals.threatens {
            notes.append(SubtextNote(
                highlight: highlightSpan(in: trimmed,
                                          contains: SignalDetector.threatLex,
                                          fallback: trimmed),
                interpretation: "ultimatum language — they want a reaction, not necessarily an ending."
            ))
        }
        if signals.hedging >= 0.4 && signals.asksFavor {
            notes.append(SubtextNote(
                highlight: highlightSpan(in: trimmed,
                                          contains: SignalDetector.hedgeLex,
                                          fallback: trimmed),
                interpretation: "they want this more than they're letting on — the hedging is performative."
            ))
        }

        // 3. Power-aware overlay
        if role.power == .authority && signals.length < 12 && !signals.warmth.isPositive {
            notes.append(SubtextNote(
                highlight: trimmed,
                interpretation: "from someone with authority, terse = displeased. don't read it as casual."
            ))
        }

        // 4. Always provide at least one note so the UI panel isn't empty.
        if notes.isEmpty {
            notes.append(SubtextNote(
                highlight: trimmed,
                interpretation: "this one reads pretty literal — there's no hidden ask. take it at face value."
            ))
        }

        return Array(notes.prefix(4))
    }

    // MARK: - Need

    private static func makeNeedLine(signals: MessageSignals,
                                     role: Relationship.Role,
                                     rng: inout SeededRNG) -> String {
        // Bias which need line we pick based on the dominant signal.
        var pool = Phrasebook.needLines

        if signals.checksIn || signals.warmth > 0.3 {
            pool = ["your time more than your words.",
                    "to feel less alone in this.",
                    "five quiet minutes with you."]
        } else if signals.guiltTrip > 0.4 {
            pool = ["to feel respected, not managed.",
                    "to drop the topic without losing.",
                    "to be heard before being corrected."]
        } else if signals.coldness > 0.4 || signals.anger > 0.5 {
            pool = ["a clean yes or no.",
                    "for this to end peacefully.",
                    "to feel respected, not managed.",
                    "less of a fix, more of a witness."]
        } else if signals.anxiety > 0.4 || signals.seeksReassurance {
            pool = ["to be reassured you still care.",
                    "to know they didn't ruin anything.",
                    "to know you'll stay."]
        } else if signals.urgency > 0.4 {
            pool = ["a clean yes or no.",
                    "an answer, not a debate.",
                    "the question they asked to be the question you answer."]
        } else if signals.passiveAggression > 0.4 {
            pool = ["to feel respected, not managed.",
                    "permission to stop performing.",
                    "a small concrete acknowledgment."]
        }

        return rng.pick(pool)
    }

    // MARK: - Highlight extraction

    private static func highlightSpan(in text: String,
                                      contains words: [String],
                                      fallback: String) -> String {
        let lower = text.lowercased()
        for w in words {
            if let r = lower.range(of: w) {
                let span = String(text[r])
                return span
            }
        }
        return condense(fallback)
    }

    private static func highlightSpan(in text: String, fallback: String) -> String {
        return condense(fallback)
    }

    /// Cap to a reasonable highlight length for UI underlines.
    private static func condense(_ s: String) -> String {
        if s.count <= 64 { return s }
        let idx = s.index(s.startIndex, offsetBy: 60)
        return String(s[..<idx]) + "…"
    }
}

private extension Double {
    var isPositive: Bool { self > 0 }
}
