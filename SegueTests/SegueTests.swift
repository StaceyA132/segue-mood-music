import Foundation
import Testing
@testable import Segue

/// Gives the same "random" numbers every time, so test results don't change.
struct FixedGenerator: RandomNumberGenerator {
    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

struct MoodPointTests {
    @Test func staysOnTheMap() {
        let point = MoodPoint(pleasantness: -3, energy: 14)
        #expect(point.pleasantness == 0)
        #expect(point.energy == 10)
    }

    @Test func measuresDistance() {
        let a = MoodPoint(pleasantness: 1, energy: 1)
        let b = MoodPoint(pleasantness: 4, energy: 5)
        #expect(a.distance(to: b) == 5)
    }

    @Test func findsTheHalfwayPoint() {
        let a = MoodPoint(pleasantness: 2, energy: 8)
        let b = MoodPoint(pleasantness: 6, energy: 4)
        #expect(a.moved(toward: b, by: 0.5) == MoodPoint(pleasantness: 4, energy: 6))
    }
}

struct SongLibraryTests {
    let songs: [Song]

    init() throws {
        songs = try SongLibrary.load()
    }

    @Test func hasEnoughSongs() {
        #expect(songs.count >= 150)
    }

    @Test func everySongIsFilledIn() {
        #expect(Set(songs.map(\.id)).count == songs.count)
        for song in songs {
            #expect((0...10).contains(song.pleasantness), "\(song.title)")
            #expect((0...10).contains(song.energy), "\(song.title)")
            #expect(!song.feelings.isEmpty, "\(song.title)")
            #expect(song.appleMusicSearchURL != nil, "\(song.title)")
        }
    }

    /// Finds empty areas of the map, where the app would have nothing good to play.
    @Test func everyMoodHasSongsNearby() {
        for pleasantness in stride(from: 1.0, through: 9.0, by: 2.0) {
            for energy in stride(from: 1.0, through: 9.0, by: 2.0) {
                let mood = MoodPoint(pleasantness: pleasantness, energy: energy)
                let nearby = songs.filter { $0.mood.distance(to: mood) <= 2 }
                #expect(nearby.count >= 3, "Too few songs near \(pleasantness), \(energy)")
            }
        }
    }
}

struct JourneyBuilderTests {
    let builder: JourneyBuilder
    let sad = MoodPoint(pleasantness: 2, energy: 2)

    init() throws {
        builder = JourneyBuilder(songs: try SongLibrary.load())
    }

    private func journey(from start: MoodPoint, to end: MoodPoint, seed: UInt64, skipping: Set<String> = []) -> [Song] {
        var generator = FixedGenerator(state: seed)
        return builder.journey(from: start, to: end, count: 8, skipping: skipping, using: &generator)
    }

    @Test(arguments: UInt64(1)...20)
    func liftStartsLowAndEndsHigh(seed: UInt64) throws {
        let end = Destination.lift.end(from: sad)
        let songs = journey(from: sad, to: end, seed: seed)
        #expect(songs.count == 8)
        let first = try #require(songs.first)
        let last = try #require(songs.last)
        #expect(first.mood.distance(to: sad) < 2)
        #expect(last.mood.distance(to: end) < 2)
    }

    @Test(arguments: UInt64(1)...20)
    func neverRepeatsAnArtist(seed: UInt64) {
        let songs = journey(from: sad, to: Destination.calm.end(from: sad), seed: seed)
        #expect(Set(songs.map(\.artist)).count == songs.count)
    }

    @Test(arguments: UInt64(1)...20)
    func hasNoBigJumps(seed: UInt64) {
        let songs = journey(from: sad, to: Destination.lift.end(from: sad), seed: seed)
        for (song, next) in zip(songs, songs.dropFirst()) {
            #expect(song.mood.distance(to: next.mood) < 4, "\(song.title) to \(next.title)")
        }
    }

    @Test func stayingKeepsTheMood() {
        for song in journey(from: sad, to: Destination.stay.end(from: sad), seed: 1) {
            #expect(song.mood.distance(to: sad) < 2)
        }
    }

    @Test func skipsRecentSongs() {
        let first = journey(from: sad, to: sad, seed: 1)
        let recent = Set(first.map(\.id))
        let second = journey(from: sad, to: sad, seed: 1, skipping: recent)
        #expect(recent.isDisjoint(with: second.map(\.id)))
    }

    @Test func handlesAnEmptyLibrary() {
        let empty = JourneyBuilder(songs: [])
        #expect(empty.journey(from: sad, to: sad).isEmpty)
        #expect(empty.bestSong(for: sad) == nil)
    }
}
