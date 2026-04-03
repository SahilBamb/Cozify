import SwiftUI

// MARK: - Hygge-Inspired Color Palette
// Built from "Amber Hearth" + "Fireside Clay" + "Honeyed Walnut" hygge palettes
struct CozyTheme {
    // Backgrounds — warm parchment & candlelit cream
    static let candlelitCream = Color(hex: "FFF8EF")
    static let warmParchment = Color(hex: "FFF1DF")
    static let linenWhite = Color(hex: "F7EFE7")

    // Warm mid-tones — honey, clay, oat
    static let honeyGold = Color(hex: "F0CF9A")
    static let firesideClay = Color(hex: "C98F7A")
    static let toastedAlmond = Color(hex: "C8A07B")
    static let softClay = Color(hex: "E2CBBD")

    // Accent — amber glow
    static let amberHearth = Color(hex: "D59A4B")
    static let burntAmber = Color(hex: "B87A3D")

    // Darks — espresso & walnut
    static let walnutBrown = Color(hex: "8B5B2E")
    static let espresso = Color(hex: "2A1C12")
    static let deepCocoa = Color(hex: "3A2B25")

    // Supporting naturals
    static let sageGreen = Color(hex: "8A8F6A")
    static let mossGreen = Color(hex: "6E7E67")
    static let dustyRose = Color(hex: "CAA0A0")
    static let mulledBerry = Color(hex: "B07A7F")
    static let warmStone = Color(hex: "B3A69A")

    // Semantic aliases
    static let textPrimary = espresso
    static let textSecondary = walnutBrown
    static let textTertiary = warmStone
    static let accent = amberHearth
    static let accentLight = honeyGold

    // Serif heading font (Georgia — warm, literary, cozy-bookshop feel)
    static func serifFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        switch weight {
        case .bold, .heavy, .black:
            return .custom("Georgia-Bold", size: size)
        case .semibold, .medium:
            return .custom("Georgia-Bold", size: size)
        default:
            return .custom("Georgia", size: size)
        }
    }

    // Rounded body font
    static func bodyFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    // Gradients
    static let backgroundGradient = LinearGradient(
        colors: [candlelitCream, warmParchment, linenWhite],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let amberGradient = LinearGradient(
        colors: [amberHearth, burntAmber],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let warmGlowGradient = LinearGradient(
        colors: [honeyGold.opacity(0.6), amberHearth.opacity(0.8)],
        startPoint: .top,
        endPoint: .bottom
    )

    static let cardGradient = LinearGradient(
        colors: [Color.white.opacity(0.85), linenWhite.opacity(0.6)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Hex Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: .alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 6:
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (255, 255, 255)
        }
        self.init(
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255
        )
    }
}

// MARK: - Atmospheric Background
struct CozyBackground: View {
    var body: some View {
        ZStack {
            CozyTheme.backgroundGradient
                .ignoresSafeArea()

            GeometryReader { geo in
                // Warm candlelight glow — top left
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [CozyTheme.honeyGold.opacity(0.35), Color.clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 180
                        )
                    )
                    .frame(width: 360, height: 360)
                    .offset(x: -80, y: -60)

                // Amber hearth glow — bottom right
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [CozyTheme.firesideClay.opacity(0.2), Color.clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 160
                        )
                    )
                    .frame(width: 320, height: 320)
                    .offset(x: geo.size.width - 120, y: geo.size.height - 280)

                // Subtle warm glow — center
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [CozyTheme.amberHearth.opacity(0.08), Color.clear],
                            center: .center,
                            startRadius: 20,
                            endRadius: 250
                        )
                    )
                    .frame(width: 500, height: 400)
                    .offset(x: geo.size.width / 2 - 250, y: geo.size.height / 2 - 200)
            }
        }
    }
}

// MARK: - Card Modifier
struct CozyCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 22)
                    .fill(Color.white.opacity(0.75))
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .fill(CozyTheme.linenWhite.opacity(0.4))
                    )
                    .shadow(color: CozyTheme.walnutBrown.opacity(0.06), radius: 16, x: 0, y: 8)
                    .shadow(color: CozyTheme.amberHearth.opacity(0.04), radius: 8, x: 0, y: 2)
            )
    }
}

extension View {
    func cozyCard() -> some View {
        modifier(CozyCardModifier())
    }
}
