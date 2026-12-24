import Foundation

/// What the app understood from the words someone typed.
struct MoodReading: Equatable, Sendable {
    enum Source: Sendable {
        case ai
        case wordList
    }

    let mood: MoodPoint
    let feelings: [String]

    /// Where they said they want to go. `nil` when they didn't say.
    let destination: Destination?
    let source: Source
}

enum MoodResult: Equatable, Sendable {
    case mood(MoodReading)

    /// They may be in danger, so show support instead of a playlist.
    case needsSupport

    /// The words didn't say enough, so ask them to use the map.
    case unclear
}
