# DECODE · UI Design

## Visual Identity
- **Palette:** Paper white `#FBFAF7` · Subway black `#0E0E0E` · Translation blue `#2C5F8D` (their bubble) · Yours green `#3F6B4A` · Highlight amber `#D4A24A` (subtext)
- **Typography:** Söhne (UI) · IBM Plex Sans (chat) · GT Sectra (decode conclusions)
- **Core motif:** Linguist's desk — one decoded message, with margin notes
- **Tone:** Bilingual, professional, never sentimental, never sentimental about toxic-family talk

## Key Screens (SwiftUI)

### 1. Onboarding
- 3 swipes:
  - Blue bubble: `they said one thing.`
  - Bubble + amber annotation: `they meant another.`
  - 3-card reply preview: `we'll translate both ways.`
- CTA: `paste your first one`

### 2. Input
- Large paste/screenshot area at top
- Below: relationship preset chips (horizontal scroll)
  - mom (chinese) · mom (western) · dad · boss · coworker · partner · in-law · client (japan) · landlord · +
- Bottom button: `decode`

### 3. The Decoded View
- 3-section vertical:
  - **WHAT THEY SAID** — original blue bubble
  - **WHAT THEY MEANT** — amber annotated subtext (`when she said "随便", she meant "i'm tired and want you to choose"`)
  - **WHAT THEY NEED** — single-line summary
- Bottom: `now write back`

### 4. Reply Composer
- 3 horizontal cards:
  - WARMER — soft, emotional
  - NEUTRAL — professional
  - BOUNDARY — firm but respectful
- Each card: copy / regenerate / let me edit
- Bottom note: `we won't send it. you copy and send.`

### 5. Iteration Mode
- "if I say this, what happens?"
- Type your draft → AI plays 3 turns ahead:
  - `they would probably reply: "..."`
  - `they would feel: ...`
  - `risk: ...`

### 6. Relationship Library
- List of relationships you've configured
- Each: 1-line learned summary (`mom (chinese) · uses 随便 to mean tired`)
- Tap → see message history (local only)
- "Forget mom" → wipes that profile + history

### 7. Share Extension
- From Messages / Mail / Slack: select text → Share → Decode
- Modal opens with that text pre-filled
- One-tap decode without app switching

### 8. Pro Paywall
- Hero: 3-layer decode animation
- Tiers: $5.99/mo · $39/yr · $59 lifetime
- Privacy line: `your messages never leave the app`

## Micro-interactions
- **Screenshot auto-redact:** names, faces, phone numbers blurred before LLM
- **Amber highlight:** points appear on key words in their message; tap for explanation
- **Voice mode:** dictate the conversation rather than paste
- **Forget button:** any relationship profile wipeable instantly

## Anti-design
- ✗ No "send this for me" button
- ✗ No public share of decodes
- ✗ No "is your relationship toxic" quiz
- ✗ No streak punishment
- ✗ No data selling

## App Store Screenshots (5)
1. Blue + amber annotation + tagline `tell me what they meant`
2. 3-section decode view
3. 3-card reply composer
4. Iteration mode 3-turn preview
5. Relationship library (local-only)

## Privacy
- All conversations stay on-device
- LLM proxy strips PII before forward to OpenAI
- "Forget" button instant + irreversible
- No backups in iCloud Drive (only optional encrypted CloudKit)
