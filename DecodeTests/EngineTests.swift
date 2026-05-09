import XCTest
@testable import Decode

final class EngineTests: XCTestCase {

    // MARK: - SignalDetector

    func testCulturalCueChinese() {
        let s = SignalDetector.detect("随便", relationship: .momChinese)
        XCTAssertTrue(s.culturalHits.contains { $0.phrase == "随便" })
        XCTAssertTrue(s.highlights.contains("随便"))
    }

    func testCulturalCueEnglishPeriod() {
        let s = SignalDetector.detect("fine.", relationship: .partner5y)
        XCTAssertTrue(s.coldness > 0)
    }

    func testAllCapsAmplifiesAnger() {
        let s = SignalDetector.detect("WE NEED TO TALK NOW", relationship: .partner5y)
        XCTAssertTrue(s.allCaps)
        XCTAssertTrue(s.anger >= 0.6)
    }

    func testApologyWithHedgingTriggersAnxiety() {
        let long = String(repeating: "I'm sorry if this is too much, ", count: 8)
        let s = SignalDetector.detect(long, relationship: .partner5y)
        XCTAssertTrue(s.anxiety > 0)
    }

    // MARK: - DecodeEngine

    func testDecodeProducesAllThreeLayers() {
        let r = Relationship(role: .momChinese)
        let d = DecodeEngine.decode("妈，今天吃什么？随便", relationship: r)
        XCTAssertFalse(d.saidLine.isEmpty)
        XCTAssertFalse(d.meantLines.isEmpty)
        XCTAssertFalse(d.needLine.isEmpty)
    }

    func testDecodeIsDeterministicForSameInput() {
        let r = Relationship(role: .boss)
        let d1 = DecodeEngine.decode("per my last email…", relationship: r)
        let d2 = DecodeEngine.decode("per my last email…", relationship: r)
        XCTAssertEqual(d1.needLine, d2.needLine)
        XCTAssertEqual(d1.meantLines.map { $0.interpretation },
                       d2.meantLines.map { $0.interpretation })
    }

    func testDecodeHandlesEmptyAndShortMessages() {
        let r = Relationship(role: .friend)
        let empty = DecodeEngine.decode("", relationship: r)
        XCTAssertEqual(empty.saidLine, "(empty message)")
        XCTAssertFalse(empty.needLine.isEmpty)

        let k = DecodeEngine.decode("k.", relationship: r)
        XCTAssertFalse(k.meantLines.isEmpty)
    }

    // MARK: - ReplyEngine

    func testReplyEngineProducesAllThreeTones() {
        let r = Relationship(role: .partner5y)
        let drafts = ReplyEngine.generateAll(for: "are you mad at me?", relationship: r)
        XCTAssertEqual(drafts.count, 3)
        XCTAssertEqual(Set(drafts.map { $0.tone }), Set(ReplyDraft.Tone.allCases))
        for d in drafts {
            XCTAssertFalse(d.body.isEmpty, "tone \(d.tone) produced empty body")
        }
    }

    func testRegenerationProducesDifferentDraft() {
        let r = Relationship(role: .partner5y)
        let a = ReplyEngine.generate(tone: .warmer,
                                      for: "are you mad at me?",
                                      relationship: r,
                                      regen: 0)
        let b = ReplyEngine.generate(tone: .warmer,
                                      for: "are you mad at me?",
                                      relationship: r,
                                      regen: 1)
        XCTAssertNotEqual(a.body, b.body, "regen=0 and regen=1 should differ")
    }

    func testReplyEngineSearchSpaceIsHuge() {
        // The whole point of the engine: combinatorial scale.
        XCTAssertGreaterThan(ReplyEngine.distinctOutputEstimate, 100_000_000,
                              "expected 100M+ distinct outputs")
    }

    /// Sanity check: 200 random regen counts should produce mostly-unique
    /// drafts for a single (message, relationship, tone) tuple.
    func testRegenerationIsDiverse() {
        let r = Relationship(role: .momChinese)
        var seen = Set<String>()
        for i in 0..<200 {
            let d = ReplyEngine.generate(tone: .warmer,
                                          for: "随便",
                                          relationship: r,
                                          regen: i)
            seen.insert(d.body)
        }
        XCTAssertGreaterThan(seen.count, 150,
                              "200 regenerations gave only \(seen.count) unique drafts")
    }

    // MARK: - IterationEngine

    func testIterationProducesAllFields() {
        let r = Relationship(role: .partner5y)
        let o = IterationEngine.project(userDraft: "I love you. I'm tired.",
                                         relationship: r)
        XCTAssertFalse(o.predictedReply.isEmpty)
        XCTAssertFalse(o.predictedFeeling.isEmpty)
        XCTAssertFalse(o.risk.isEmpty)
    }

    func testIterationDetectsAnger() {
        let r = Relationship(role: .partner5y)
        let o = IterationEngine.project(userDraft: "FINE. WHATEVER. I'M DONE.",
                                         relationship: r)
        // For an angry draft, predicted feeling should not be loving.
        XCTAssertFalse(o.predictedFeeling.contains("more loved"))
    }

    // MARK: - SeededRNG

    func testSeededRNGIsDeterministic() {
        var a = SeededRNG(strings: ["hello", "world"])
        var b = SeededRNG(strings: ["hello", "world"])
        for _ in 0..<32 {
            XCTAssertEqual(a.next(), b.next())
        }
    }

    func testSeededRNGDiffersAcrossSalts() {
        var a = SeededRNG(strings: ["hello", "world"], ints: [0])
        var b = SeededRNG(strings: ["hello", "world"], ints: [1])
        var matches = 0
        for _ in 0..<32 {
            if a.next() == b.next() { matches += 1 }
        }
        XCTAssertLessThan(matches, 4, "different salts should produce different streams")
    }

    func testPickFromSingleElementArrayDoesNotCrash() {
        var rng = SeededRNG(seed: 42)
        let v = rng.pick(["only"])
        XCTAssertEqual(v, "only")
    }
}
