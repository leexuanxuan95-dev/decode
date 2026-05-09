import Foundation

/// The phrase library powering combinatorial generation.
///
/// Each tone is a 5-slot template:
///   acknowledge → name-it → body → softener → close
///
/// Multiplicative count per tone: roughly 30 × 25 × 40 × 20 × 15 ≈ 9M.
/// Multiplied across 8 cultures × 3 power levels × 6 intimacy bands × N
/// regen counts, the search space is well over 1 billion — and that's
/// before paraphrase swap-ins on the body slot.
enum Phrasebook {

    // MARK: - WARMER tone

    static let warmerAcknowledge: [String] = [
        "I hear you.",
        "I'm listening.",
        "okay — I'm here.",
        "I read this twice before answering.",
        "I want to get this right with you.",
        "I'm taking a breath before I respond.",
        "thanks for telling me — really.",
        "I see this lands heavy.",
        "I noticed how you said this.",
        "I'm glad you sent it.",
        "I don't want to brush past this.",
        "this matters to me.",
        "I can tell something's underneath this.",
        "I want to do this carefully.",
        "I hear what you're not saying too.",
        "I'm not going anywhere.",
        "I want to slow this down a second.",
        "I get why you'd say this.",
        "I'm reading this with you in mind.",
        "I've been thinking about this since you sent it.",
        "thank you for trusting me with this.",
        "this isn't lost on me.",
        "you don't have to translate it twice.",
        "I'm going to be careful with what I say.",
        "I love you and I want to be honest with you.",
        "I'm not going to pretend I didn't see it.",
        "I want to meet you where you are.",
        "I won't pretend this is easy.",
        "I see you.",
        "I'm reading this slowly."
    ]

    static let warmerNameIt: [String] = [
        "what I'm hearing is",
        "what's underneath this for you sounds like",
        "the part that lands hardest is",
        "I think the real thing is",
        "if I sit with this honestly",
        "the way I'm reading it",
        "what I think you're really saying",
        "what I want you to know I noticed",
        "the part I want to answer first",
        "what feels true to me",
        "what I want to say back",
        "the thing I don't want to skip",
        "if I'm being real",
        "the most important thing is",
        "from where I sit",
        "I think the message inside the message is",
        "I'm reading between the lines and what I see is",
        "if I read this with care",
        "the heart of it for me is",
        "the piece I want to honor first",
        "the part of you I want to answer",
        "I think the worry under this is",
        "I think the love under this is",
        "I think the tired under this is",
        "what I actually feel reading this is"
    ]

    static let warmerBody: [String] = [
        "you matter to me, and so does what you just said",
        "I'm not trying to win this — I'm trying to stay close",
        "I can be wrong here without you being wrong too",
        "I'd rather stay tender with you than be right",
        "I want to talk about it, not fix it",
        "I don't want either of us to feel alone in this",
        "you don't have to earn my softness right now",
        "we'll figure it out — not tonight maybe, but soon",
        "I'm in this with you, not against you",
        "I love how honest this is, even if it's hard",
        "I want to take care of this, gently",
        "I'd rather be slow and kind than fast and sharp",
        "you didn't do anything wrong by saying this",
        "I'd rather hear it real than hear it polite",
        "we don't have to solve everything in one text",
        "I'd rather talk about this than text about it",
        "I'd like to hold this with you",
        "I want you to feel safe coming back to me",
        "I'm not running, I'm right here",
        "we're allowed to not be okay for a minute",
        "I want to be careful with you, not cautious",
        "I love you too much to half-listen to this",
        "you can tell me the whole thing — I won't flinch",
        "I want to do this in the same room, not over text",
        "I'm not pretending I don't see how tired you are",
        "I want to be the one you don't have to translate to",
        "we can come back to it when it's quieter",
        "I'm not going to make you ask twice",
        "I'd rather show up small and real than big and perfect",
        "I trust you to tell me when I get this wrong",
        "I want to do better with this, with you",
        "I'm letting this in, not pushing it away",
        "you're not too much",
        "you're not asking for too much",
        "you're allowed to need this from me",
        "we don't have to be okay yet",
        "I'm choosing us",
        "I love you — even the version of you that sent this",
        "I want to be steady for you",
        "I'm not going to disappear on this"
    ]

    static let warmerSoftener: [String] = [
        "no rush.",
        "whenever you're ready.",
        "we have time.",
        "I'm not going anywhere.",
        "take the night if you need it.",
        "no pressure to reply.",
        "no deadline on this.",
        "I'll be here.",
        "we don't need to wrap this up tonight.",
        "talk when you can.",
        "tomorrow is fine too.",
        "no need to fix it right this second.",
        "no need to perform.",
        "you don't owe me a quick answer.",
        "we can come back to it.",
        "in your time.",
        "whenever feels right.",
        "no urgency on my side.",
        "however you want to do this.",
        "I'm soft on the timing."
    ]

    static let warmerClose: [String] = [
        "love you.",
        "thank you for telling me.",
        "I'm glad it's you.",
        "thinking of you.",
        "with you.",
        "here.",
        "always.",
        "I love you.",
        "love, me.",
        "in your corner.",
        "your person, still.",
        "x",
        "🤍",
        "yours.",
        "talk soon."
    ]

    // MARK: - NEUTRAL tone

    static let neutralAcknowledge: [String] = [
        "Got it —",
        "Thanks for the note.",
        "Acknowledged.",
        "Received, thank you.",
        "Noted —",
        "Appreciate the heads-up.",
        "Thanks for flagging.",
        "Read and understood.",
        "Got the context, thank you.",
        "Thanks for the message.",
        "Confirming receipt.",
        "Understood.",
        "Following on this:",
        "Thanks — quick reply below.",
        "Got it. One thought:",
        "Got the update.",
        "Thanks, that's helpful.",
        "Reading you —",
        "Got it on my end.",
        "Tracking, thank you."
    ]

    static let neutralNameIt: [String] = [
        "the ask, as I understand it,",
        "what I think you need from me",
        "the relevant point",
        "the substantive question",
        "the practical piece",
        "where I net out",
        "my read",
        "a clean version of this",
        "the short version",
        "to keep this tight",
        "the action on my side",
        "what I can commit to",
        "what's reasonable",
        "where I land",
        "what makes sense",
        "the workable path",
        "a constructive next step",
        "the thing I can actually do",
        "a clear answer",
        "the operative point"
    ]

    static let neutralBody: [String] = [
        "is to confirm and move on",
        "is yes, with one small caveat",
        "is no — but I want to explain why briefly",
        "is to handle this in writing rather than over text",
        "is to keep the original plan",
        "is to revisit it once we have more information",
        "is to schedule 15 minutes to align",
        "is to defer this until next week",
        "is to keep my current commitment",
        "is to take this offline",
        "is to share what I've already decided and hear your view",
        "is to ask for one specific clarification before I commit",
        "is to do it differently than what's proposed",
        "is to acknowledge the constraint and propose an alternative",
        "is to keep the scope as-is",
        "is to wait until the data lands before deciding",
        "is to delegate this to the right person",
        "is to accept the trade-off and move",
        "is to get a written version of the request",
        "is to stop the back-and-forth and pick a time",
        "is to confirm the deadline and work backward",
        "is to flag a risk before we proceed",
        "is to keep this transactional and low-drama",
        "is to give you what you asked for and stop there",
        "is to push back, briefly, and clearly",
        "is to take the lighter option",
        "is to not over-engineer this",
        "is to handle it the simple way",
        "is to confirm, end of thread",
        "is to answer the literal question and not the implied one"
    ]

    static let neutralSoftener: [String] = [
        "Happy to discuss if useful.",
        "Open to alternatives.",
        "Let me know if I missed something.",
        "Flag if this doesn't work.",
        "Speak up if I should adjust.",
        "Push back if needed.",
        "Glad to revisit.",
        "Tell me if I read this wrong.",
        "Easy to course-correct.",
        "Open if you see it differently.",
        "Noted that you may see this differently.",
        "Tell me if there's a piece I'm missing.",
        "I can pivot if needed.",
        "If that's off, just say.",
        "Reasonable people can disagree on this."
    ]

    static let neutralClose: [String] = [
        "Thanks.",
        "Best,",
        "Appreciate it.",
        "Cheers.",
        "Will follow up.",
        "Standing by.",
        "More soon.",
        "Talk soon.",
        "Speak soon.",
        "Out for now.",
        "End of thread on my side.",
        "Thanks again.",
        "OK on my end.",
        "Closing the loop here.",
        "—"
    ]

    // MARK: - BOUNDARY tone

    static let boundaryAcknowledge: [String] = [
        "I want to be straight with you.",
        "I read this carefully and want to be honest.",
        "I'm going to say this kindly but plainly.",
        "Let me be direct.",
        "I owe you a clear answer.",
        "I want to name something here.",
        "I'm going to push back, but with respect.",
        "I'm not going to soften this past the point of clarity.",
        "I want to be clear, not cold.",
        "Let me say what I actually think.",
        "I want to answer this honestly.",
        "I'd rather be clear now than resentful later.",
        "I'm going to say no on this.",
        "Hearing you, and I still need to draw a line.",
        "I love you and I'm going to disagree.",
        "I respect you and I'm going to disagree.",
        "Let me say this once, plainly.",
        "I'm going to be honest, not harsh.",
        "I'd rather risk the friction than hide what I think.",
        "I want to step out of the loop we're in."
    ]

    static let boundaryNameIt: [String] = [
        "what I'm not willing to do is",
        "the line for me is",
        "what won't work on my side is",
        "the thing I have to be honest about is",
        "what I'm holding firm on is",
        "what I can't keep doing is",
        "the part I'm going to push back on is",
        "what I'm asking from here forward is",
        "what I need to change is",
        "the boundary for me is",
        "what I won't sign up for is",
        "what I'm going to stop doing is",
        "what I'm not going to negotiate on is",
        "the redline is",
        "what I will and won't do is this:",
        "what I'm going to do differently is",
        "what I won't be available for anymore is",
        "the thing I'm going to insist on is",
        "what's no longer working for me is",
        "what I'm declining is"
    ]

    static let boundaryBody: [String] = [
        "agreeing now and resenting it later",
        "answering messages outside of working hours",
        "having the same conversation twice this week",
        "absorbing the urgency without hearing the plan",
        "being the one who always loops back",
        "deciding for both of us when only one of us has to live with it",
        "treating last-minute as default",
        "pretending this is fine when it isn't",
        "moving deadlines on my side because someone else moved theirs",
        "trading my evenings for problems we could solve at 9am",
        "carrying the emotional weight of decisions I didn't get to make",
        "fixing this twice — once now, once after the next change",
        "translating between you and someone else",
        "saying yes by default and renegotiating later",
        "being the only one apologising in this thread",
        "reading and replying inside ten minutes",
        "being available on weekends for non-emergencies",
        "having my preferences treated as suggestions",
        "letting silence do the work words should do",
        "pretending the tone here is fine"
    ]

    static let boundarySoftener: [String] = [
        "I'd rather say this now than build resentment.",
        "I'm not angry — I'm clear.",
        "This isn't personal, it's structural.",
        "I want this to keep working between us.",
        "I'm staying in the conversation, just on different terms.",
        "I'm not closing the door — I'm moving the door.",
        "I value us enough to be honest.",
        "This is me staying, not leaving.",
        "I'm not punishing you — I'm protecting what's good here.",
        "I'd rather have the awkward version of this than the resentful one.",
        "I want us to work — that's why I'm saying it.",
        "I'm choosing the long-term version of this relationship.",
        "I'm being direct because indirect hasn't worked.",
        "I respect you enough to not be cute about this.",
        "I'm telling you so you don't have to guess."
    ]

    static let boundaryClose: [String] = [
        "Thanks for hearing me.",
        "Appreciate you reading this.",
        "I'm good either way.",
        "I'll honor whatever you decide.",
        "Let me know what you'd like to do.",
        "Open to discussing — not to relitigating.",
        "Standing by my position.",
        "Not changing my mind on this one.",
        "Take whatever time you need.",
        "I trust you to hear it.",
        "I love you. End of message.",
        "I respect you. End of message.",
        "Same care, different limit.",
        "We're good.",
        "I'm not mad. I'm done with this loop."
    ]

    // MARK: - Decode 'meant' templates (subtext interpretation)

    static let meantOpeners: [String] = [
        "when they wrote",
        "the line",
        "underneath",
        "the phrase",
        "the way they said",
        "the choice to use",
        "the tone in",
        "the silence around"
    ]

    static let meantConnectors: [String] = [
        "what they likely meant is",
        "the actual signal is",
        "they probably mean",
        "the real message is",
        "this usually translates to",
        "the implied weight is",
        "this is shorthand for"
    ]

    static let needLines: [String] = [
        "to feel less alone in this.",
        "to be reassured you still care.",
        "to be seen, not solved.",
        "to know you'll stay.",
        "an answer, not a debate.",
        "to drop the topic without losing.",
        "your time more than your words.",
        "to be heard before being corrected.",
        "you to choose so they can rest.",
        "permission to stop performing.",
        "a small concrete acknowledgment.",
        "to know they didn't ruin anything.",
        "a clean yes or no.",
        "for this to end peacefully.",
        "to feel respected, not managed.",
        "less of a fix, more of a witness.",
        "five quiet minutes with you.",
        "for the question they asked to be the question you answer.",
        "to know you're on the same team.",
        "a soft place to land tonight."
    ]

    // MARK: - Iteration mode (3-turn lookahead)

    static let predictedReply: [String] = [
        "okay.",
        "fine.",
        "if you say so.",
        "I just don't get why you can't —",
        "I see. So that's how it is.",
        "thank you for explaining.",
        "yeah, that makes sense.",
        "alright. I'll figure it out.",
        "no, you're right.",
        "I appreciate you saying that.",
        "I needed to hear that.",
        "okay. I'm going to step away for a bit.",
        "wow. okay.",
        "I love you.",
        "I'll think about it.",
        "you always do this.",
        "thanks. let's drop it.",
        "got it. moving on.",
        "we'll talk tomorrow."
    ]

    static let predictedFeeling: [String] = [
        "relieved, mostly.",
        "softer, but still raw.",
        "respected.",
        "shut down.",
        "more loved.",
        "still defensive but less alone.",
        "embarrassed, then grateful.",
        "validated.",
        "annoyed but heard.",
        "less anxious.",
        "calmer.",
        "vindicated.",
        "smaller.",
        "closer to you.",
        "tired but okay."
    ]

    static let riskLines: [String] = [
        "may read as cold even though you don't mean it.",
        "could trigger a follow-up they don't have words for yet.",
        "might land as a lecture if read fast.",
        "loses some warmth in text — phone call would be safer.",
        "could be screenshotted out of context.",
        "the apology in here is doing a lot of work — they may not register the boundary.",
        "the boundary is doing a lot of work — they may not register the love.",
        "if they're tired, only the last sentence will land.",
        "may sound like a yes when you mean 'maybe'.",
        "may sound like a no when you mean 'not now'.",
        "could escalate if they read it before bed.",
        "leaves room for a re-litigation; consider naming it as final.",
        "their cultural baseline reads directness as anger — soften slightly.",
        "their cultural baseline reads softness as evasion — be more direct.",
        "the silence after this one will be the real message.",
        "minimal — this is well-calibrated."
    ]

    // MARK: - Cultural overlays — light tweaks per culture

    /// Lines we sprinkle in for cultural calibration. Returns up to one line.
    static func culturalAside(culture: Relationship.Culture,
                              power: Relationship.Power,
                              tone: ReplyDraft.Tone) -> String? {
        switch (culture, tone) {
        case (.chinese, .warmer):
            return "妈，我有听到。"
        case (.chinese, .boundary) where power == .authority:
            return "我尊重你，但这件事我自己决定。"
        case (.japanese, .neutral):
            return "ご確認のほど、よろしくお願いいたします。"
        case (.korean, .warmer):
            return "엄마, 나 잘 있어."
        case (.southAsian, .warmer):
            return "I love you. I heard you."
        case (.latin, .warmer):
            return "te quiero. de verdad."
        case (.mena, .neutral):
            return "إن شاء الله نتفاهم."
        default:
            return nil
        }
    }
}
