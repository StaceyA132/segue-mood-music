import Foundation
import Testing
@testable import Segue

struct DestinationTests {
    @Test func liftNeverBringsAGoodMoodDown() {
        let thrilled = MoodPoint(pleasantness: 9.5, energy: 9)
        #expect(Destination.lift.end(from: thrilled) == thrilled)
    }

    @Test func calmNeverAddsEnergy() {
        let still = MoodPoint(pleasantness: 9, energy: 1)
        #expect(Destination.calm.end(from: still) == still)
    }

    @Test func liftSettlesAnger() {
        let angry = MoodPoint(pleasantness: 1, energy: 9.5)
        #expect(Destination.lift.end(from: angry) == MoodPoint(pleasantness: 8.5, energy: 7))
    }
}

struct JourneyEditorTests {
    let library: [Song]
    let journey: Journey

    init() throws {
        library = try SongLibrary.load()
        let sad = MoodPoint(pleasantness: 2, energy: 2)
        let end = Destination.lift.end(from: sad)
        journey = Journey(
            feelings: ["sad"],
            destination: .lift,
            songs: JourneyBuilder(songs: library).journey(from: sad, to: end)
        )
    }

    @Test(arguments: Nudge.allCases)
    func keepsWhatWasHeardAndChangesTheRest(nudge: Nudge) {
        let changed = JourneyEditor(library: library).nudge(journey, at: 3, nudge)
        #expect(changed.songs.count == journey.songs.count)
        #expect(changed.songs[..<3] == journey.songs[..<3])
        #expect(changed.songs[3].id != journey.songs[3].id)
        #expect(Set(changed.songs.map(\.artist)).count == changed.songs.count)
    }

    @Test func worksOnTheLastSong() {
        let last = journey.songs.count - 1
        let changed = JourneyEditor(library: library).nudge(journey, at: last, .calmer)
        #expect(changed.songs.count == journey.songs.count)
        #expect(changed.songs[last].id != journey.songs[last].id)
    }

    @Test func ignoresAnImpossibleIndex() {
        let changed = JourneyEditor(library: library).nudge(journey, at: 99, .happier)
        #expect(changed.songs == journey.songs)
    }
}

struct SongReasonTests {
    private func song(_ id: String, _ pleasantness: Double, _ energy: Double) -> Song {
        Song(id: id, title: id, artist: id, pleasantness: pleasantness, energy: energy, feelings: ["warm"])
    }

    @Test func explainsEachStep() {
        let journey = Journey(
            feelings: [],
            destination: .lift,
            songs: [song("a", 2, 2), song("b", 4, 2), song("c", 4, 5), song("d", 8, 7)]
        )
        #expect(SongReason.text(for: 0, in: journey).hasPrefix("Starts close"))
        #expect(SongReason.text(for: 1, in: journey).hasPrefix("A little brighter"))
        #expect(SongReason.text(for: 2, in: journey).hasPrefix("A little more energy"))
        #expect(SongReason.text(for: 3, in: journey).hasPrefix("Where you wanted"))
        #expect(SongReason.text(for: 9, in: journey).isEmpty)
    }
}
