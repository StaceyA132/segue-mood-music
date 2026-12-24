import Foundation

/// The "not quite" buttons.
enum Nudge: String, CaseIterable, Identifiable, Sendable {
    case happier = "Happier"
    case calmer = "Calmer"
    case moreEnergy = "More energy"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .happier: "face.smiling"
        case .calmer: "leaf.fill"
        case .moreEnergy: "bolt.fill"
        }
    }

    func applied(to mood: MoodPoint) -> MoodPoint {
        switch self {
        case .happier: MoodPoint(pleasantness: mood.pleasantness + 2, energy: mood.energy)
        case .calmer: MoodPoint(pleasantness: mood.pleasantness, energy: mood.energy - 2)
        case .moreEnergy: MoodPoint(pleasantness: mood.pleasantness, energy: mood.energy + 2)
        }
    }
}
