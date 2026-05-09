import Foundation

/// Deterministic, splittable RNG used by the decode + reply engines.
///
/// Why deterministic: the same (message, relationship, regen) tuple should
/// produce the same draft so users can come back to a conversation and not
/// see results shuffled out from under them. We vary regen-count to get a
/// new draft on demand.
///
/// Implementation: SplitMix64 — tiny, fast, good distribution.
struct SeededRNG: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        // Avoid the well-known SplitMix(0)==0 fixed point.
        self.state = seed == 0 ? 0x9E37_79B9_7F4A_7C15 : seed
    }

    /// Combine arbitrary string + integer salts into a stable seed.
    /// Why FNV-1a over UTF-8 bytes (not Swift's Hasher): Swift's Hasher is
    /// process-randomized, so the same input would yield different RNG
    /// streams across launches. We need cross-launch determinism so that
    /// reopening a conversation shows the same drafts as last time.
    init(strings: [String], ints: [Int] = []) {
        var h: UInt64 = 0xcbf2_9ce4_8422_2325
        for s in strings {
            for b in s.utf8 {
                h ^= UInt64(b)
                h &*= 0x0000_0100_0000_01B3
            }
            h ^= 0x5A5A_5A5A_5A5A_5A5A
        }
        for i in ints {
            h ^= UInt64(bitPattern: Int64(i))
            h &*= 0x0000_0100_0000_01B3
        }
        self.init(seed: h)
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    /// Pick one element from a non-empty array.
    mutating func pick<T>(_ xs: [T]) -> T {
        precondition(!xs.isEmpty, "SeededRNG.pick on empty array")
        let i = Int(next() % UInt64(xs.count))
        return xs[i]
    }

    /// Pick a unique subset of `k` elements (or fewer if `xs.count < k`).
    mutating func pickK<T>(_ xs: [T], k: Int) -> [T] {
        guard k > 0, !xs.isEmpty else { return [] }
        var pool = xs
        var picked: [T] = []
        let n = min(k, pool.count)
        picked.reserveCapacity(n)
        for _ in 0..<n {
            let i = Int(next() % UInt64(pool.count))
            picked.append(pool.remove(at: i))
        }
        return picked
    }

    /// Probability gate. `p ∈ [0,1]`.
    mutating func chance(_ p: Double) -> Bool {
        let bound = UInt64(max(0.0, min(1.0, p)) * Double(UInt64.max))
        return next() < bound
    }
}
