import Foundation

/// One week of the night sky. Works out which stars belong in it and where they go.
struct SkyWeek: Equatable, Sendable {
    let interval: DateInterval
    private let calendar: Calendar

    init?(containing date: Date, calendar: Calendar = .current) {
        guard let interval = calendar.dateInterval(of: .weekOfYear, for: date) else { return nil }
        self.interval = interval
        self.calendar = calendar
    }

    /// The week `count` weeks away. Negative numbers go back in time.
    func moved(by count: Int) -> SkyWeek? {
        guard let date = calendar.date(byAdding: .weekOfYear, value: count, to: interval.start) else { return nil }
        return SkyWeek(containing: date, calendar: calendar)
    }

    // DateInterval counts its last moment as inside, but that moment belongs to next week.
    func contains(_ date: Date) -> Bool {
        date >= interval.start && date < interval.end
    }

    /// 0 is the start of the week and 1 is the end.
    func position(of date: Date) -> Double {
        date.timeIntervalSince(interval.start) / interval.duration
    }

    /// The first moment of each of the seven days.
    var days: [Date] {
        (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: interval.start) }
    }
}
