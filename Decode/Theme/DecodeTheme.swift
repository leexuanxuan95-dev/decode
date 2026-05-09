import SwiftUI

/// Visual identity from UI.md — paper white / subway black / translation
/// blue / yours green / amber subtext highlight.
enum DecodeTheme {

    // MARK: - Brand colors

    /// Paper white background.
    static let paper        = Color(red: 0.984, green: 0.980, blue: 0.969)
    /// Subway black ink.
    static let subway       = Color(red: 0.055, green: 0.055, blue: 0.055)
    /// Translation blue — their bubble.
    static let translation  = Color(red: 0.173, green: 0.373, blue: 0.553)
    static let translationDeep = Color(red: 0.110, green: 0.275, blue: 0.443)
    /// Yours green — your bubble / CTA tint accent.
    static let yours        = Color(red: 0.247, green: 0.420, blue: 0.290)
    /// Highlight amber — subtext annotations.
    static let amber        = Color(red: 0.831, green: 0.635, blue: 0.290)
    static let amberSoft    = Color(red: 0.964, green: 0.876, blue: 0.706)

    static let hairline     = Color(red: 0.792, green: 0.776, blue: 0.733)
    static let inkSoft      = Color(red: 0.290, green: 0.278, blue: 0.259)
    static let paperDeep    = Color(red: 0.949, green: 0.937, blue: 0.910)

    // MARK: - Adaptive surfaces

    /// Background for full screens — paper white in light, near-black in dark.
    static var surface: Color {
        Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 0.078, green: 0.078, blue: 0.078, alpha: 1)
                : UIColor(red: 0.984, green: 0.980, blue: 0.969, alpha: 1)
        })
    }

    /// Card background — paperDeep light, slightly lifted dark.
    static var card: Color {
        Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 0.122, green: 0.122, blue: 0.118, alpha: 1)
                : UIColor(red: 0.949, green: 0.937, blue: 0.910, alpha: 1)
        })
    }

    /// Primary ink — flips to paper in dark mode.
    static var ink: Color {
        Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 0.984, green: 0.980, blue: 0.969, alpha: 1)
                : UIColor(red: 0.055, green: 0.055, blue: 0.055, alpha: 1)
        })
    }

    /// Soft secondary text.
    static var inkSecondary: Color {
        Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 0.78, green: 0.78, blue: 0.74, alpha: 1)
                : UIColor(red: 0.32, green: 0.31, blue: 0.29, alpha: 1)
        })
    }

    static var hairlineAdaptive: Color {
        Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(white: 0.25, alpha: 1)
                : UIColor(red: 0.792, green: 0.776, blue: 0.733, alpha: 1)
        })
    }
}

// MARK: - Typography

/// Per UI.md: Söhne (UI), IBM Plex Sans (chat), GT Sectra (decode conclusions).
/// All three are commercial — we substitute system equivalents that hold the
/// same role: SF (UI), system-rounded (chat), .serif (decode conclusions).
enum DecodeFont {
    static func ui(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    static func chat(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    /// Used for decode "conclusion" lines — WHAT THEY MEANT, WHAT THEY NEED.
    static func conclusion(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    /// All-caps section labels (WHAT THEY SAID etc.).
    static func sectionLabel() -> Font {
        .system(size: 11, weight: .semibold, design: .default)
    }
}
