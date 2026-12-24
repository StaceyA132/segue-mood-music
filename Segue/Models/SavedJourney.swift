import Foundation
import SwiftData

/// A journey in the mood diary. It stays on this phone.
///
/// It keeps the feelings the app understood, but never the sentence that was typed.
@Model
final class SavedJourney {
    @Attribute(.unique) var journeyID: UUID
    var date: Date
    var pleasantness: Double
    var energy: Double
    var feelings: [String]
    var destinationName: String
    var songIDs: [String]

    init(journey: Journey, start: MoodPoint, date: Date = .now) {
        journeyID = journey.id
        self.date = date
        pleasantness = start.pleasantness
        energy = start.energy
        feelings = journey.feelings
        destinationName = journey.destination.rawValue
        songIDs = journey.songs.map(\.id)
    }

    var mood: MoodPoint {
        MoodPoint(pleasantness: pleasantness, energy: energy)
    }

    /// Builds the same playlist again. Songs since removed from songs.json are left out.
    func replay(from library: [Song]) -> Journey {
        Journey(
            feelings: feelings,
            destination: Destination(rawValue: destinationName) ?? .stay,
            songs: songIDs.compactMap { id in library.first { $0.id == id } }
        )
    }
}
