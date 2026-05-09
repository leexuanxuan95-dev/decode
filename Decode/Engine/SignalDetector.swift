import Foundation

/// Surface-level cues we extract from a message before deciding what it
/// "really" means. Detection runs in pure Swift — no LLM call, no network.
struct MessageSignals: Hashable {
    /// Affect signals
    var anger: Double = 0
    var hurt: Double = 0
    var anxiety: Double = 0
    var coldness: Double = 0
    var warmth: Double = 0
    var passiveAggression: Double = 0
    var guiltTrip: Double = 0
    var hedging: Double = 0
    var urgency: Double = 0
    var loveBomb: Double = 0
    var sarcasm: Double = 0

    /// Intent signals
    var asksFavor: Bool = false
    var asksAttention: Bool = false
    var assignsBlame: Bool = false
    var checksIn: Bool = false
    var withholds: Bool = false
    var threatens: Bool = false
    var apologizes: Bool = false
    var seeksReassurance: Bool = false

    /// Stylometric
    var length: Int = 0          // chars
    var sentenceCount: Int = 0
    var hasQuestion: Bool = false
    var hasExclaim: Bool = false
    var hasEllipsis: Bool = false
    var hasPeriod: Bool = false  // formal "k." style period
    var allCaps: Bool = false
    var emojiCount: Int = 0
    var endsWithDot: Bool = false
    var oneWord: Bool = false

    /// Cultural cue hits — substring matches, not LLM.
    var culturalHits: [CulturalCue] = []
    /// Important highlighted spans — used by the UI to underline subtext.
    var highlights: [String] = []
}

/// A culturally-loaded phrase. The interpretation is a *template seed* —
/// the engine paraphrases it before showing.
struct CulturalCue: Hashable {
    let phrase: String
    let interpretation: String
    let cultures: Set<Relationship.Culture>
}

enum SignalDetector {

    // MARK: - Cue dictionary (compiled once)

    /// A compact set of phrases that are notoriously misread across
    /// cultures and power lines. Each cue maps to a *seed* interpretation
    /// the phrasebook later paraphrases.
    static let cues: [CulturalCue] = [
        // Mandarin / Chinese family
        .init(phrase: "随便", interpretation: "i'm tired and want you to choose",
              cultures: [.chinese]),
        .init(phrase: "都行", interpretation: "i don't want to fight about this — pick something",
              cultures: [.chinese]),
        .init(phrase: "你看着办", interpretation: "i'm withdrawing — figure it out yourself",
              cultures: [.chinese]),
        .init(phrase: "没事", interpretation: "i'm not okay but won't say so directly",
              cultures: [.chinese]),
        .init(phrase: "你怎么了", interpretation: "i'm worried but it sounds like an interrogation",
              cultures: [.chinese]),
        .init(phrase: "你吃饭了吗", interpretation: "this is care, not a logistics question",
              cultures: [.chinese]),
        .init(phrase: "为你好", interpretation: "they're framing control as protection",
              cultures: [.chinese]),
        .init(phrase: "别管了", interpretation: "stop pressing — they're embarrassed",
              cultures: [.chinese]),
        .init(phrase: "辛苦了", interpretation: "you're seen — this is real warmth",
              cultures: [.chinese, .japanese]),
        .init(phrase: "妈妈不容易", interpretation: "guilt invocation, asking you to drop the disagreement",
              cultures: [.chinese]),
        // Japanese workplace
        .init(phrase: "検討します", interpretation: "polite no — not a real follow-up",
              cultures: [.japanese]),
        .init(phrase: "難しい", interpretation: "this is a refusal, softened",
              cultures: [.japanese]),
        .init(phrase: "前向きに", interpretation: "a stall — don't expect movement this week",
              cultures: [.japanese]),
        .init(phrase: "お疲れ様", interpretation: "ritual closer — not a real check-in",
              cultures: [.japanese]),
        // English idioms that hide intent
        .init(phrase: "k", interpretation: "the period after \"k\" is the message",
              cultures: [.western]),
        .init(phrase: "k.", interpretation: "this is anger compressed into one letter",
              cultures: [.western]),
        .init(phrase: "fine.", interpretation: "they are not fine",
              cultures: [.western]),
        .init(phrase: "we'll see", interpretation: "soft no — don't plan around this",
              cultures: [.western]),
        .init(phrase: "we need to talk", interpretation: "raised stakes — they've been thinking about this",
              cultures: [.western]),
        .init(phrase: "interesting", interpretation: "they disagree but won't engage now",
              cultures: [.western]),
        .init(phrase: "as discussed", interpretation: "they're papering over a disagreement",
              cultures: [.western]),
        .init(phrase: "per my last email", interpretation: "they are annoyed at being repeated to",
              cultures: [.western]),
        .init(phrase: "circle back", interpretation: "polite stall — not a real follow-up",
              cultures: [.western]),
        .init(phrase: "noted", interpretation: "received but not agreed",
              cultures: [.western]),
        .init(phrase: "no worries if not", interpretation: "they want it but won't push",
              cultures: [.western]),
        .init(phrase: "just checking in", interpretation: "a wanting message wearing casual clothes",
              cultures: [.western]),
        .init(phrase: "do whatever you want", interpretation: "they have a strong preference and feel unheard",
              cultures: [.western]),
        .init(phrase: "i guess", interpretation: "reluctant agreement — listen for the unspoken disagreement",
              cultures: [.western]),
        .init(phrase: "...", interpretation: "the silence is doing the talking",
              cultures: [.western, .chinese, .japanese, .korean, .southAsian, .latin, .mena, .mixed]),
        // Korean family
        .init(phrase: "밥 먹었어", interpretation: "this is care expressed as logistics",
              cultures: [.korean, .chinese]),
        // South-Asian family
        .init(phrase: "beta", interpretation: "endearment + bid for attention; not casual",
              cultures: [.southAsian]),
        // Latin family
        .init(phrase: "no es nada", interpretation: "there is something — they're protecting you from it",
              cultures: [.latin]),
        // MENA family
        .init(phrase: "إن شاء الله", interpretation: "may or may not happen — don't anchor on a yes",
              cultures: [.mena]),
    ]

    // MARK: - Lexicons

    static let angerLex     = ["fine", "fine.", "whatever", "do whatever", "sure.", "great.",
                                "lovely.", "perfect.", "amazing.", "thanks for nothing"]
    static let hurtLex      = ["i thought", "i hoped", "i guess i", "after everything",
                                "you don't even", "you didn't"]
    static let anxietyLex   = ["are you mad", "did i", "is something wrong", "should i",
                                "i'm sorry if", "tell me if", "please respond"]
    static let coldLex      = ["k", "k.", "ok.", "okay.", "noted", "got it.", "fine."]
    static let warmthLex    = ["love you", "miss you", "proud of you", "thinking of you",
                                "辛苦了", "take care", "mahal kita"]
    static let paLex        = ["must be nice", "wish i had time", "as i said before",
                                "as discussed", "per my last email", "if you say so",
                                "just an fyi", "going forward"]
    static let guiltLex     = ["after all i", "妈妈不容易", "i sacrificed", "do you know how hard",
                                "i'm just an old", "when i was your age", "for you i"]
    static let hedgeLex     = ["maybe", "kind of", "sort of", "i think", "perhaps",
                                "possibly", "we could", "if it's not too much", "no pressure"]
    static let urgencyLex   = ["asap", "today", "right now", "urgent", "deadline",
                                "by eod", "by close of business", "time-sensitive", "需要尽快"]
    static let loveBombLex  = ["you're the best", "no one like you", "only you understand",
                                "i can't do this without you"]
    static let blameLex     = ["you always", "you never", "because of you", "你总是", "你从来不"]
    static let threatLex    = ["or else", "you'll regret", "we're done", "i'll leave",
                                "find someone else", "i can't keep doing this"]
    static let apologyLex   = ["i'm sorry", "sorry for", "my bad", "apologies", "对不起",
                                "ごめんなさい", "申し訳"]
    static let reassureLex  = ["am i", "are we", "do you still", "are you sure",
                                "you still love me", "are we good"]
    static let favorLex     = ["could you", "can you", "would you mind", "i need",
                                "i was wondering if", "请你", "お願いします"]
    static let attentionLex = ["call me", "come over", "come home", "where are you",
                                "are you there", "u up"]
    static let withholdLex  = ["nothing", "it's nothing", "never mind", "forget it",
                                "doesn't matter", "随便", "都行", "你看着办"]

    // MARK: - Detection

    /// Turn a raw message string into a structured `MessageSignals`.
    static func detect(_ raw: String,
                       relationship: Relationship.Role) -> MessageSignals {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let lower = trimmed.lowercased()
        var s = MessageSignals()

        s.length = trimmed.count
        s.sentenceCount = max(1, trimmed
            .split(whereSeparator: { ".!?。！？".contains($0) })
            .count)
        s.hasQuestion = trimmed.contains("?") || trimmed.contains("？")
        s.hasExclaim = trimmed.contains("!") || trimmed.contains("！")
        s.hasEllipsis = trimmed.contains("...") || trimmed.contains("…")
        s.hasPeriod = trimmed.hasSuffix(".") || trimmed.hasSuffix("。")
        s.endsWithDot = s.hasPeriod
        s.allCaps = trimmed.count >= 4 &&
            trimmed == trimmed.uppercased() &&
            trimmed.contains(where: { $0.isLetter })
        s.emojiCount = trimmed.unicodeScalars.reduce(0) { acc, sc in
            acc + (sc.properties.isEmoji && sc.value > 0x238C ? 1 : 0)
        }
        s.oneWord = !trimmed.contains(" ") && trimmed.count <= 8

        // Lexical scoring
        s.anger             = score(lower, in: angerLex)
        s.hurt              = score(lower, in: hurtLex)
        s.anxiety           = score(lower, in: anxietyLex)
        s.coldness          = score(lower, in: coldLex)
        s.warmth            = score(lower, in: warmthLex)
        s.passiveAggression = score(lower, in: paLex)
        s.guiltTrip         = score(lower, in: guiltLex)
        s.hedging           = score(lower, in: hedgeLex)
        s.urgency           = score(lower, in: urgencyLex)
        s.loveBomb          = score(lower, in: loveBombLex)

        s.assignsBlame      = anyHit(lower, in: blameLex)
        s.threatens         = anyHit(lower, in: threatLex)
        s.apologizes        = anyHit(lower, in: apologyLex)
        s.seeksReassurance  = anyHit(lower, in: reassureLex)
        s.asksFavor         = anyHit(lower, in: favorLex)
        s.asksAttention     = anyHit(lower, in: attentionLex)
        s.withholds         = anyHit(lower, in: withholdLex)
        s.checksIn          = lower.contains("how are you") ||
                              lower.contains("how's it going") ||
                              lower.contains("吃饭了吗")

        // Sarcasm: short message + period + positive word
        if s.length < 18 && s.hasPeriod &&
           (lower.contains("great.") || lower.contains("perfect.") ||
            lower.contains("lovely.") || lower.contains("amazing.")) {
            s.sarcasm = 0.85
        }

        // Cultural cues
        for cue in cues where cue.cultures.contains(relationship.culture) {
            if lower.contains(cue.phrase.lowercased()) ||
               trimmed.contains(cue.phrase) {
                s.culturalHits.append(cue)
                s.highlights.append(cue.phrase)
            }
        }

        // Rule: very short cold messages from authority figures = real coldness
        if s.length <= 4 && s.coldness > 0 { s.coldness += 0.3 }
        // Rule: long message + apology lexicon + hedging = anxious bid for repair
        if s.length > 120 && s.apologizes && s.hedging > 0.2 { s.anxiety += 0.4 }
        // Rule: all caps amplifies anger / urgency
        if s.allCaps { s.anger = max(s.anger, 0.6); s.urgency += 0.3 }

        return s
    }

    // MARK: - Helpers

    private static func score(_ text: String, in lex: [String]) -> Double {
        var hits = 0
        for w in lex where text.contains(w) { hits += 1 }
        return min(1.0, Double(hits) * 0.4)
    }

    private static func anyHit(_ text: String, in lex: [String]) -> Bool {
        for w in lex where text.contains(w) { return true }
        return false
    }
}
