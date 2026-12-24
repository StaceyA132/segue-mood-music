import Foundation

/// Where the person wants the music to take them.
nonisolated enum Destination: String, CaseIterable, Identifiable, Sendable {
    case lift = "Lift me up"
    case calm = "Calm me down"
    case stay = "Stay here"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .lift: "sun.max.fill"
        case .calm: "moon.fill"
        case .stay: "waveform"
        }
    }

    var explanation: String {
        switch self {
        case .lift: "Starts with your mood, then slowly gets happier"
        case .calm: "Starts with your mood, then slowly gets softer"
        case .stay: "Songs that match how you feel right now"
        }
    }

    /// The spot on the mood map where the journey should end.
    func end(from start: MoodPoint) -> MoodPoint {
        switch self {
        case .stay: start
        case .lift:
            // Someone who already feels great shouldn't be brought down.
            MoodPoint(
                pleasantness: max(8.5, start.pleasantness),
                energy: start.pleasantness >= 5 ? max(7, start.energy) : 7
            )
        case .calm:
            MoodPoint(
                pleasantness: max(7.5, start.pleasantness),
                energy: min(2, start.energy)
            )
        }
    }
}
