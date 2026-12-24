import Foundation

/// Picks songs that move from one mood to another in small steps.
nonisolated struct JourneyBuilder: Sendable {
    let songs: [Song]

    /// At each step, choose randomly between this many of the best songs,
    /// so the same mood doesn't always give the same playlist.
    var choicesPerStep = 3

    /// The one song that fits a mood best.
    func bestSong(for mood: MoodPoint, skipping recentIDs: Set<String> = []) -> Song? {
        var generator = SystemRandomNumberGenerator()
        return journey(from: mood, to: mood, count: 1, skipping: recentIDs, using: &generator).first
    }

    func journey(
        from start: MoodPoint,
        to end: MoodPoint,
        count: Int = 8,
        skipping recentIDs: Set<String> = []
    ) -> [Song] {
        var generator = SystemRandomNumberGenerator()
        return journey(from: start, to: end, count: count, skipping: recentIDs, using: &generator)
    }

    /// Tests pass in their own random generator, so they get the same answer every time.
    func journey(
        from start: MoodPoint,
        to end: MoodPoint,
        count: Int,
        skipping recentIDs: Set<String>,
        using generator: inout some RandomNumberGenerator
    ) -> [Song] {
        guard count > 0 else { return [] }

        let stepLength = count > 1 ? start.distance(to: end) / Double(count - 1) : 0
        var available = songs.filter { !recentIDs.contains($0.id) }
        var picked: [Song] = []

        for step in 0..<count {
            let fraction = count > 1 ? Double(step) / Double(count - 1) : 0
            let target = start.moved(toward: end, by: fraction)

            // Lower scores are better.
            let best = available
                .map { song in
                    (song: song, score: score(song, target: target, previous: picked.last, stepLength: stepLength))
                }
                .sorted { ($0.score, $0.song.id) < ($1.score, $1.song.id) }
                .prefix(max(choicesPerStep, 1))

            guard let choice = best.randomElement(using: &generator)?.song else { break }
            picked.append(choice)

            // One song per artist keeps the journey varied.
            available.removeAll { $0.artist == choice.artist }
        }
        return picked
    }

    /// How far a song is from where this step should be,
    /// plus a penalty when it would be a big jump from the song before it.
    private func score(_ song: Song, target: MoodPoint, previous: Song?, stepLength: Double) -> Double {
        let miss = song.mood.distance(to: target)
        guard let previous else { return miss }

        let jump = song.mood.distance(to: previous.mood)
        let extraJump = max(0, jump - stepLength - 1)
        return miss + extraJump * 0.5
    }
}
