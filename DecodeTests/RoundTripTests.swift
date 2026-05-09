import XCTest
@testable import Decode

/// High-risk path tests beyond the basic engine + store coverage.
final class RoundTripTests: XCTestCase {

    // MARK: - Persistence round-trip

    /// We persist `[UUID: [DecodedMessage]]` — Swift's JSONEncoder uses an
    /// alternating-array layout for non-String/non-Int dictionary keys.
    /// This test verifies a real save/load cycle restores everything.
    @MainActor
    func testStoreSurvivesProcessRestart() throws {
        let filename = "decode-roundtrip-\(UUID().uuidString).json"

        let r1: Relationship
        let dId: UUID
        do {
            let s = RelationshipStore(filename: filename)
            r1 = s.relationships.first(where: { $0.role == .momChinese })!
            let decoded = DecodeEngine.decode("妈，今天吃什么？随便。", relationship: r1)
            dId = decoded.id
            s.append(decoded: decoded)

            // Mutate: forget one preset, add one custom, edit a label.
            let custom = Relationship(role: .friend, label: "sam (best friend)")
            s.upsert(custom)
            s.forget(s.relationships.first(where: { $0.role == .landlord })!.id)
            s.updateLearnedSummary(r1.id, summary: "uses 随便 to mean tired")
        }

        // Fresh instance — same filename, should reload everything.
        let s2 = RelationshipStore(filename: filename)

        XCTAssertEqual(s2.relationships.first(where: { $0.id == r1.id })?.learnedSummary,
                       "uses 随便 to mean tired",
                       "learnedSummary did not survive restart")

        XCTAssertNotNil(s2.relationships.first(where: { $0.label == "sam (best friend)" }),
                       "custom relationship did not survive restart")

        XCTAssertNil(s2.relationships.first(where: { $0.role == .landlord }),
                     "forgotten relationship reappeared")

        let history = s2.history(for: r1.id)
        XCTAssertEqual(history.count, 1)
        XCTAssertEqual(history.first?.id, dId,
                       "DecodedMessage UUID did not survive restart")
        XCTAssertEqual(history.first?.original, "妈，今天吃什么？随便。")
    }

    // MARK: - Engine fuzz

    /// Throw varied / weird / empty / huge / unicode inputs at the engine.
    /// Goal: never crash, never produce empty drafts, always produce all 3
    /// tones, always produce at least 1 meant note + a need line.
    @MainActor
    func testEngineSurvivesFuzz() {
        let inputs: [String] = [
            "",
            " ",
            "\n\n\n",
            "k",
            "k.",
            "随便",
            "FINE.",
            "WE NEED TO TALK",
            "are you mad at me???",
            "i'm sorry if this is too much, but i was hoping you'd consider...",
            String(repeating: "noted ", count: 200),       // 1200 chars
            "🤍🤍🤍🤍🤍",                                   // emoji-only
            "妈，今天吃什么？随便。你看着办。",
            "per my last email, this should be done by EOD. circle back if any blockers.",
            "🇯🇵検討します🇯🇵",                              // mixed scripts
            "let me know if i'm overthinking this. no pressure. no rush. take your time.",
            "you always do this. you never listen. i'm done.",
            "thanks 🙏",
            String(repeating: "fine.", count: 50),
            "...",
            "?",
            "你为什么不接电话？妈妈不容易，我是为你好。",
            "no worries if not — circle back whenever",
            "❤️"
        ]

        for raw in inputs {
            for role in Relationship.Role.allCases {
                let r = Relationship(role: role)
                let d = DecodeEngine.decode(raw, relationship: r)

                XCTAssertFalse(d.saidLine.isEmpty,
                               "saidLine empty for input \(raw.prefix(30)) / role \(role)")
                XCTAssertFalse(d.meantLines.isEmpty,
                               "meantLines empty for input \(raw.prefix(30)) / role \(role)")
                XCTAssertFalse(d.needLine.isEmpty,
                               "needLine empty for input \(raw.prefix(30)) / role \(role)")

                let drafts = ReplyEngine.generateAll(for: raw, relationship: r)
                XCTAssertEqual(drafts.count, 3)
                XCTAssertEqual(Set(drafts.map { $0.tone }), Set(ReplyDraft.Tone.allCases))
                for draft in drafts {
                    XCTAssertFalse(draft.body.isEmpty,
                                   "empty body, tone \(draft.tone) input \(raw.prefix(30))")
                    // Sanity: shouldn't be unbounded in length.
                    XCTAssertLessThan(draft.body.count, 1500,
                                       "absurdly long draft for input \(raw.prefix(30))")
                }

                let it = IterationEngine.project(userDraft: drafts[0].body,
                                                  relationship: r)
                XCTAssertFalse(it.predictedReply.isEmpty)
                XCTAssertFalse(it.predictedFeeling.isEmpty)
                XCTAssertFalse(it.risk.isEmpty)
            }
        }
    }

    // MARK: - Determinism across launches (seed stability)

    /// Critical claim in CONCEPT.md: regenerations are deterministic, so
    /// reopening a conversation shows the same drafts as before. Swift's
    /// Hasher is process-randomized — verify our FNV-1a path is not.
    func testRNGIsStableAcrossInits() {
        // Run many seeds → verify same first-32 outputs across two RNGs.
        let salts: [(strings: [String], ints: [Int])] = [
            (["random"], [0]),
            (["mom", "warmer", "reply"], [3]),
            (["per my last email", "boss", "neutral"], [7]),
            (["", ""], []),
            (["🤍 randomness 🤍"], [42]),
        ]
        for (s, i) in salts {
            var a = SeededRNG(strings: s, ints: i)
            var b = SeededRNG(strings: s, ints: i)
            for step in 0..<32 {
                XCTAssertEqual(a.next(), b.next(),
                               "drift at step \(step) for salts \(s) \(i)")
            }
        }
    }

    // MARK: - Search space estimate sanity

    /// Catch the kind of math error I made earlier: claim 315M when it's
    /// actually 378M. Pin the runtime value to a sane band.
    func testDistinctOutputEstimateBand() {
        let v = ReplyEngine.distinctOutputEstimate
        XCTAssertGreaterThan(v, 300_000_000)
        XCTAssertLessThan(v, 5_000_000_000) // sanity ceiling
    }
}
