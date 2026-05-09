import SwiftUI

// MARK: - Bubbles

/// Their bubble — translation blue, leading-aligned.
struct TheirBubble: View {
    let text: String
    /// Optional spans to highlight in amber.
    var highlights: [String] = []

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                if highlights.isEmpty {
                    Text(text)
                        .font(DecodeFont.chat(16))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)
                } else {
                    HighlightedText(text: text, highlights: highlights)
                        .multilineTextAlignment(.leading)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(DecodeTheme.translation)
            .clipShape(BubbleShape(direction: .leading))
            .accessibilityElement(children: .combine)
            .accessibilityLabel("their message: \(text)")

            Spacer(minLength: 36)
        }
    }
}

/// Your bubble — yours green, trailing-aligned.
struct YourBubble: View {
    let text: String
    var body: some View {
        HStack {
            Spacer(minLength: 36)
            Text(text)
                .font(DecodeFont.chat(16))
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(DecodeTheme.yours)
                .clipShape(BubbleShape(direction: .trailing))
        }
    }
}

private struct BubbleShape: Shape {
    enum Direction { case leading, trailing }
    let direction: Direction

    func path(in rect: CGRect) -> Path {
        let big: CGFloat = 18
        let small: CGFloat = 4
        let radii = RectangleCornerRadii(
            topLeading: big,
            bottomLeading: direction == .leading  ? small : big,
            bottomTrailing: direction == .trailing ? small : big,
            topTrailing: big
        )
        return UnevenRoundedRectangle(cornerRadii: radii).path(in: rect)
    }
}

// MARK: - Highlighted text (amber subtext)

/// Renders `text` with each `highlights[i]` substring drawn in amber bold.
struct HighlightedText: View {
    let text: String
    let highlights: [String]
    var baseColor: Color = .white

    var body: some View {
        Text(buildAttributed())
            .font(DecodeFont.chat(16))
            .foregroundStyle(baseColor)
    }

    private func buildAttributed() -> AttributedString {
        var attr = AttributedString(text)
        attr.foregroundColor = baseColor
        for span in highlights where !span.isEmpty {
            if let range = attr.range(of: span) {
                attr[range].backgroundColor = DecodeTheme.amber.opacity(0.55)
                attr[range].foregroundColor = DecodeTheme.subway
                attr[range].font = .system(size: 16, weight: .semibold)
            }
        }
        return attr
    }
}

// MARK: - Section card (linguist's-desk panel)

struct SectionCard<Content: View>: View {
    let label: String
    let accent: Color
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Rectangle()
                    .fill(accent)
                    .frame(width: 18, height: 2)
                Text(label)
                    .font(DecodeFont.sectionLabel())
                    .foregroundStyle(accent)
                    .tracking(2)
            }
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(DecodeTheme.card)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(DecodeTheme.hairlineAdaptive.opacity(0.4), lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

// MARK: - Pill / chip

struct PresetChip: View {
    let label: String
    let isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(DecodeFont.ui(13, weight: .medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? DecodeTheme.ink : DecodeTheme.card)
                .foregroundStyle(isSelected ? DecodeTheme.surface : DecodeTheme.ink)
                .overlay(
                    Capsule().strokeBorder(DecodeTheme.hairlineAdaptive.opacity(0.5),
                                            lineWidth: 0.5)
                )
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("relationship preset: \(label)")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

// MARK: - Primary / secondary buttons

struct PrimaryButton: View {
    let title: String
    var isLoading: Bool = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView().tint(DecodeTheme.surface)
                }
                Text(title)
                    .font(DecodeFont.ui(15, weight: .semibold))
                    .tracking(0.5)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(DecodeTheme.ink)
            .foregroundStyle(DecodeTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }
}

struct GhostButton: View {
    let title: String
    var systemImage: String? = nil
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let s = systemImage { Image(systemName: s) }
                Text(title).font(DecodeFont.ui(13, weight: .medium))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .foregroundStyle(DecodeTheme.ink)
            .background(DecodeTheme.card)
            .overlay(
                Capsule().strokeBorder(DecodeTheme.hairlineAdaptive.opacity(0.5),
                                        lineWidth: 0.5)
            )
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Section label

struct SectionLabel: View {
    let text: String
    var accent: Color = DecodeTheme.ink

    var body: some View {
        Text(text)
            .font(DecodeFont.sectionLabel())
            .tracking(2)
            .foregroundStyle(accent)
    }
}

// MARK: - Linguist margin note (decode conclusions)

struct MarginNote: View {
    let text: String
    var body: some View {
        Text(text)
            .font(DecodeFont.conclusion(15, weight: .regular))
            .foregroundStyle(DecodeTheme.ink)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, 10)
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(DecodeTheme.amber)
                    .frame(width: 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
