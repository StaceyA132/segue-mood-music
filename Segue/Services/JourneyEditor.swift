import Foundation

/// Changes a journey after it has started.
struct JourneyEditor: Sendable {
    let library: [Song]

    /// Replaces the current song and everything after it. Songs already heard stay put.
    func nudge(_ journey: Journey, at index: Int, _ nudge: Nudge) -> Journey {
        guard journey.songs.indices.contains(index) else { return journey }

        let heard = journey.songs[..<index]
        let current = journey.songs[index]
        let start = nudge.applied(to: current.mood)

        // Skip artists that were already played, plus the song they just turned down.
        let heardArtists = Set(heard.map(\.artist))
        var skipped = Set(library.filter { heardArtists.contains($0.artist) }.map(\.id))
        skipped.insert(current.id)

        // When they chose to stay, the nudged mood is the new place to stay.
        let end = journey.destination.end(from: start)
        let replacements = JourneyBuilder(songs: library)
            .journey(from: start, to: end, count: journey.songs.count - index, skipping: skipped)

        var result = journey
        result.songs = Array(heard) + replacements
        return result
    }
}
