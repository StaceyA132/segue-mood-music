import SwiftUI

/// Segue's look: a dark screen lit by one soft glow that follows the mood.
enum Afterglow {
    static let background = Color(red: 0x15 / 255.0, green: 0x12 / 255.0, blue: 0x1F / 255.0)
    static let text = Color(red: 0xF6 / 255.0, green: 0xF1 / 255.0, blue: 0xFF / 255.0)
    static let mutedText = text.opacity(0.72)
    static let card = Color.white.opacity(0.09)
    static let cornerRadius: CGFloat = 24

    /// The color for a spot on the mood map.
    ///
    /// Each corner has its own color, and the middle is orchid.
    /// Without the orchid, mixing all four corners would give gray.
    static func color(for mood: MoodPoint) -> Color {
        let mix = rgb(for: mood)
        return Color(red: mix.red, green: mix.green, blue: mix.blue)
    }

    struct RGB: Equatable {
        var red: Double
        var green: Double
        var blue: Double

        init(_ red: Double, _ green: Double, _ blue: Double) {
            self.red = red / 255
            self.green = green / 255
            self.blue = blue / 255
        }

        func mixed(with other: RGB, by amount: Double) -> RGB {
            var result = self
            result.red += (other.red - red) * amount
            result.green += (other.green - green) * amount
            result.blue += (other.blue - blue) * amount
            return result
        }
    }

    private static let indigo = RGB(0x5B, 0x6C, 0xE0) // low and heavy
    private static let coral = RGB(0xFF, 0x6B, 0x57) // tense
    private static let teal = RGB(0x4F, 0xC3, 0xB5) // calm
    private static let amber = RGB(0xFF, 0xC1, 0x45) // happy
    private static let orchid = RGB(0xC7, 0x7D, 0xD6) // in between

    static func rgb(for mood: MoodPoint) -> RGB {
        let across = eased(mood.pleasantness / 10)
        let up = eased(mood.energy / 10)
        let low = indigo.mixed(with: teal, by: across)
        let high = coral.mixed(with: amber, by: across)
        let corners = low.mixed(with: high, by: up)

        let center = MoodPoint(pleasantness: 5, energy: 5)
        let nearCenter = max(0, 1 - mood.distance(to: center) / 4)
        return corners.mixed(with: orchid, by: nearCenter)
    }

    /// Pulls values toward 0 and 1, so moods near a corner keep that corner's color.
    private static func eased(_ value: Double) -> Double {
        value * value * (3 - 2 * value)
    }
}

/// The full-screen glow behind every screen.
struct GlowBackground: View {
    let mood: MoodPoint
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let glow = Afterglow.color(for: mood)

        ZStack {
            Afterglow.background
            RadialGradient(
                colors: [glow.opacity(0.55), glow.opacity(0.18), .clear],
                center: .top,
                startRadius: 0,
                endRadius: 620
            )
        }
        .ignoresSafeArea()
        .animation(reduceMotion ? nil : .easeInOut(duration: 1.2), value: mood)
        .accessibilityHidden(true)
    }
}

extension View {
    func afterglowCard() -> some View {
        padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Afterglow.card, in: RoundedRectangle(cornerRadius: Afterglow.cornerRadius))
    }
}

/// The one bright button on each screen.
struct AfterglowButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Afterglow.background)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Afterglow.text, in: Capsule())
            .opacity(isEnabled ? 1 : 0.4)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}
