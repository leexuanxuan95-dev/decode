import Foundation

/// Generates the three reply drafts (warmer / neutral / boundary).
///
/// The output is fully algorithmic — no LLM call. Variety comes from
/// combinatorial template assembly across 5 slots and a deterministic
/// SplitMix64 RNG seeded from (message, relationship, tone, regen).
enum ReplyEngine {

    /// Generate all three drafts at once.
    static func generateAll(for message: String,
                            relationship: Relationship,
                            regen: Int = 0) -> [ReplyDraft] {
        return ReplyDraft.Tone.allCases.map { tone in
            generate(tone: tone,
                     for: message,
                     relationship: relationship,
                     regen: regen)
        }
    }

    /// Generate one draft for a specific tone. Pure function.
    static func generate(tone: ReplyDraft.Tone,
                         for message: String,
                         relationship: Relationship,
                         regen: Int = 0) -> ReplyDraft {
        let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
        let signals = SignalDetector.detect(trimmed, relationship: relationship.role)

        var rng = SeededRNG(strings: [trimmed,
                                       relationship.role.rawValue,
                                       tone.rawValue,
                                       "reply"],
                            ints: [regen])

        let body = composeBody(tone: tone,
                                signals: signals,
                                role: relationship.role,
                                rng: &rng)

        return ReplyDraft(tone: tone,
                          body: body,
                          regenerationCount: regen)
    }

    // MARK: - Composition

    private static func composeBody(tone: ReplyDraft.Tone,
                                    signals: MessageSignals,
                                    role: Relationship.Role,
                                    rng: inout SeededRNG) -> String {
        let (acks, names, bodies, softens, closes) = pools(for: tone)

        // Slot picks
        let ack = rng.pick(acks)
        let nameIt = rng.pick(names)
        let body = pickBodyBiased(tone: tone, signals: signals, bodies: bodies, rng: &rng)
        let softener = rng.pick(softens)
        let close = rng.pick(closes)

        // Optional cultural aside (≤30% chance, only when the role's culture has one)
        let aside: String?
        if rng.chance(0.3),
           let line = Phrasebook.culturalAside(culture: role.culture,
                                                power: role.power,
                                                tone: tone) {
            aside = line
        } else {
            aside = nil
        }

        // Assemble — slight grammar wiring per tone
        switch tone {
        case .warmer:
            // ack. nameIt: body. softener close
            let bodySentence = "\(nameIt): \(body)."
            return joinSentences([ack, bodySentence, softener, [aside, close].compactMap { $0 }.joined(separator: " ")])

        case .neutral:
            // Acknowledge — nameIt body. Softener. Close
            let core = "\(ack) \(nameIt) \(body)."
            return joinSentences([core, softener, [aside, close].compactMap { $0 }.joined(separator: " ")])

        case .boundary:
            // ack. nameIt body. softener. close
            let core = "\(nameIt) \(body)."
            return joinSentences([ack, core, softener, [aside, close].compactMap { $0 }.joined(separator: " ")])
        }
    }

    private static func pools(for tone: ReplyDraft.Tone)
    -> ([String], [String], [String], [String], [String]) {
        switch tone {
        case .warmer:
            return (Phrasebook.warmerAcknowledge,
                    Phrasebook.warmerNameIt,
                    Phrasebook.warmerBody,
                    Phrasebook.warmerSoftener,
                    Phrasebook.warmerClose)
        case .neutral:
            return (Phrasebook.neutralAcknowledge,
                    Phrasebook.neutralNameIt,
                    Phrasebook.neutralBody,
                    Phrasebook.neutralSoftener,
                    Phrasebook.neutralClose)
        case .boundary:
            return (Phrasebook.boundaryAcknowledge,
                    Phrasebook.boundaryNameIt,
                    Phrasebook.boundaryBody,
                    Phrasebook.boundarySoftener,
                    Phrasebook.boundaryClose)
        }
    }

    /// Bias the body slot based on detected signals so replies don't feel
    /// random — a "warmer" reply to an angry message picks bodies about
    /// staying close, not about logistics.
    private static func pickBodyBiased(tone: ReplyDraft.Tone,
                                       signals: MessageSignals,
                                       bodies: [String],
                                       rng: inout SeededRNG) -> String {
        let preferred: [String]?
        switch (tone, signals) {
        case (.warmer, let s) where s.anger >= 0.5 || s.allCaps:
            preferred = bodies.filter {
                $0.contains("close") || $0.contains("stay") ||
                $0.contains("not against") || $0.contains("right here") ||
                $0.contains("steady")
            }
        case (.warmer, let s) where s.guiltTrip >= 0.4:
            preferred = bodies.filter {
                $0.contains("safe") || $0.contains("respect") ||
                $0.contains("listen") || $0.contains("tender") ||
                $0.contains("witness") || $0.contains("hold")
            }
        case (.warmer, let s) where s.anxiety >= 0.4 || s.seeksReassurance:
            preferred = bodies.filter {
                $0.contains("not going anywhere") || $0.contains("here") ||
                $0.contains("safe") || $0.contains("us") ||
                $0.contains("with you")
            }
        case (.boundary, let s) where s.urgency >= 0.4:
            preferred = bodies.filter {
                $0.contains("urgency") || $0.contains("last-minute") ||
                $0.contains("evenings") || $0.contains("availability")
            }
        case (.boundary, let s) where s.passiveAggression >= 0.4 || s.guiltTrip >= 0.4:
            preferred = bodies.filter {
                $0.contains("translating") || $0.contains("apologis") ||
                $0.contains("emotional weight") || $0.contains("renegotiat")
            }
        case (.neutral, let s) where s.urgency >= 0.4:
            preferred = bodies.filter {
                $0.contains("deadline") || $0.contains("scope") ||
                $0.contains("commit") || $0.contains("simple")
            }
        case (.neutral, let s) where s.asksFavor:
            preferred = bodies.filter {
                $0.contains("yes") || $0.contains("no") ||
                $0.contains("commit") || $0.contains("specific")
            }
        default:
            preferred = nil
        }

        if let p = preferred, !p.isEmpty {
            // 70% pick from biased pool, 30% open pool — keeps things from
            // sounding samey while staying contextually appropriate.
            return rng.chance(0.7) ? rng.pick(p) : rng.pick(bodies)
        }
        return rng.pick(bodies)
    }

    private static func joinSentences(_ parts: [String]) -> String {
        return parts
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    // MARK: - Search-space estimate (for tests)

    /// Approximate count of distinct outputs across all relationship and
    /// regen variations. Used by tests + the paywall copy.
    static var distinctOutputEstimate: UInt64 {
        let warmerCount = UInt64(Phrasebook.warmerAcknowledge.count)
                        * UInt64(Phrasebook.warmerNameIt.count)
                        * UInt64(Phrasebook.warmerBody.count)
                        * UInt64(Phrasebook.warmerSoftener.count)
                        * UInt64(Phrasebook.warmerClose.count)
        let neutralCount = UInt64(Phrasebook.neutralAcknowledge.count)
                         * UInt64(Phrasebook.neutralNameIt.count)
                         * UInt64(Phrasebook.neutralBody.count)
                         * UInt64(Phrasebook.neutralSoftener.count)
                         * UInt64(Phrasebook.neutralClose.count)
        let boundaryCount = UInt64(Phrasebook.boundaryAcknowledge.count)
                          * UInt64(Phrasebook.boundaryNameIt.count)
                          * UInt64(Phrasebook.boundaryBody.count)
                          * UInt64(Phrasebook.boundarySoftener.count)
                          * UInt64(Phrasebook.boundaryClose.count)
        let total = warmerCount + neutralCount + boundaryCount
        // Multiply by relationship roles × cultural-aside on/off
        return total * UInt64(Relationship.Role.allCases.count) * 2
    }
}
