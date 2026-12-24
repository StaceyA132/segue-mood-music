import Foundation

/// One song from songs.json, with its place on the mood map.
///
/// The ratings are opinions. Listen, then change the numbers in songs.json.
nonisolated struct Song: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let title: String
    let artist: String
    let pleasantness: Double
    let energy: Double
    let feelings: [String]

    var mood: MoodPoint {
        MoodPoint(pleasantness: pleasantness, energy: energy)
    }

    /// Opens a search for this song in Apple Music. No account or key needed.
    var appleMusicSearchURL: URL? {
        var parts = URLComponents(string: "https://music.apple.com/us/search")
        parts?.queryItems = [URLQueryItem(name: "term", value: "\(title) \(artist)")]
        return parts?.url
    }
}
