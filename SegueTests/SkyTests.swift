import Foundation
import Testing
@testable import Segue

struct SkyWeekTests {
    let calendar: Calendar
    let week: SkyWeek

    init() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "America/New_York"))
        calendar.firstWeekday = 1
        self.calendar = calendar
        let wednesday = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 20)))
        week = try #require(SkyWeek(containing: wednesday, calendar: calendar))
    }

    private func date(_ day: Int, hour: Int = 0) throws -> Date {
        try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour)))
    }

    @Test func holdsOnlyItsOwnDays() throws {
        let sunday = try date(20)
        let nextSunday = try date(27)
        let saturdayBefore = try date(19, hour: 23)
        #expect(week.contains(sunday))
        #expect(!week.contains(nextSunday))
        #expect(!week.contains(saturdayBefore))
        #expect(week.days.count == 7)
    }

    @Test func placesDaysFromLeftToRight() throws {
        let start = try date(20)
        let middle = try date(23, hour: 12)
        #expect(week.position(of: start) == 0)
        #expect(week.position(of: middle) == 0.5)
    }

    @Test func movesBetweenWeeks() throws {
        let lastWeek = try #require(week.moved(by: -1))
        let day = try date(15)
        #expect(lastWeek.contains(day))
        #expect(lastWeek.moved(by: 1) == week)
    }
}

struct SavedJourneyTests {
    @Test func replaysTheSameSongs() throws {
        let library = try SongLibrary.load()
        let start = MoodPoint(pleasantness: 3, energy: 4)
        let journey = Journey(
            feelings: ["restless"],
            destination: .calm,
            songs: JourneyBuilder(songs: library).journey(from: start, to: Destination.calm.end(from: start))
        )
        let saved = SavedJourney(journey: journey, start: start)
        let replay = saved.replay(from: library)

        #expect(saved.mood == start)
        #expect(replay.songs == journey.songs)
        #expect(replay.destination == .calm)
        #expect(replay.feelings == ["restless"])
        // A new id means changing the replay leaves the diary alone.
        #expect(replay.id != journey.id)
    }
}
