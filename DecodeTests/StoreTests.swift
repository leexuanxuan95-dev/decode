import XCTest
@testable import Decode

@MainActor
final class StoreTests: XCTestCase {

    private func makeStore() -> RelationshipStore {
        // Unique tmp file per test so we don't bleed state between runs.
        let id = UUID().uuidString
        return RelationshipStore(filename: "decode-test-\(id).json")
    }

    func testDefaultsAreSeeded() {
        let s = makeStore()
        XCTAssertFalse(s.relationships.isEmpty)
        XCTAssertEqual(Set(s.relationships.map { $0.role }).count,
                       s.relationships.count,
                       "no duplicate roles in defaults")
    }

    func testUpsertAppendsThenReplaces() {
        let s = makeStore()
        let count = s.relationships.count
        let r = Relationship(role: .friend, label: "sam")
        s.upsert(r)
        XCTAssertEqual(s.relationships.count, count + 1)

        var updated = r
        updated.label = "sam (best friend)"
        s.upsert(updated)
        XCTAssertEqual(s.relationships.count, count + 1)
        XCTAssertEqual(s.relationships.first { $0.id == r.id }?.label,
                       "sam (best friend)")
    }

    func testForgetWipesRelationshipAndHistory() {
        let s = makeStore()
        let r = s.relationships[0]
        let d = DecodeEngine.decode("test", relationship: r)
        s.append(decoded: d)
        XCTAssertFalse(s.history(for: r.id).isEmpty)

        s.forget(r.id)
        XCTAssertTrue(s.history(for: r.id).isEmpty)
        XCTAssertNil(s.relationships.first { $0.id == r.id })
    }

    func testHistoryIsCappedAndNewestFirst() {
        let s = makeStore()
        let r = s.relationships[0]
        for i in 0..<150 {
            let d = DecodedMessage(original: "msg \(i)",
                                    relationshipId: r.id,
                                    saidLine: "msg \(i)",
                                    meantLines: [],
                                    needLine: "x")
            s.append(decoded: d)
        }
        let h = s.history(for: r.id)
        XCTAssertLessThanOrEqual(h.count, 100)
        XCTAssertEqual(h.first?.original, "msg 149")
    }
}
