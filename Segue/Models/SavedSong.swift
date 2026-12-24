import Foundation
import SwiftData

/// A favorite. Only the song's id is saved; the rest comes from songs.json.
@Model
final class SavedSong {
    @Attribute(.unique) var songID: String
    var savedAt: Date

    init(songID: String, savedAt: Date = .now) {
        self.songID = songID
        self.savedAt = savedAt
    }
}
