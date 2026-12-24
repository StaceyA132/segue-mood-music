import Foundation

/// A spot on the mood map.
///
/// Pleasantness goes from 0 (awful) to 10 (wonderful).
/// Energy goes from 0 (very still) to 10 (very intense).
nonisolated struct MoodPoint: Codable, Hashable, Sendable {
    let pleasantness: Double
    let energy: Double

    /// Values outside 0...10 are pulled back to the edge of the map.
    init(pleasantness: Double, energy: Double) {
        self.pleasantness = min(max(pleasantness, 0), 10)
        self.energy = min(max(energy, 0), 10)
    }

    /// Straight-line distance between two spots. Smaller means more alike.
    func distance(to other: MoodPoint) -> Double {
        let across = pleasantness - other.pleasantness
        let up = energy - other.energy
        return (across * across + up * up).squareRoot()
    }

    /// A spot part of the way to `end`. 0 is here, 1 is `end`, 0.5 is halfway.
    func moved(toward end: MoodPoint, by fraction: Double) -> MoodPoint {
        MoodPoint(
            pleasantness: pleasantness + (end.pleasantness - pleasantness) * fraction,
            energy: energy + (end.energy - energy) * fraction
        )
    }
}
