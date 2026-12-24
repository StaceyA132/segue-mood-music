import Foundation

/// Writes the one line that says why a song is in the journey.
/// It only describes the ratings in songs.json, so it can't make anything up.
enum SongReason {
    static func text(for index: Int, in journey: Journey) -> String {
        guard journey.songs.indices.contains(index) else { return "" }
        let song = journey.songs[index]
        let feelings = song.feelings.formatted(.list(type: .and))

        if index == 0 { return "Starts close to where you are: \(feelings)." }
        if journey.destination == .stay { return "Stays with your mood: \(feelings)." }
        if index == journey.songs.count - 1 { return "Where you wanted to end up: \(feelings)." }
        return "\(change(from: journey.songs[index - 1].mood, to: song.mood)): \(feelings)."
    }

    private static func change(from old: MoodPoint, to new: MoodPoint) -> String {
        let pleasantness = new.pleasantness - old.pleasantness
        let energy = new.energy - old.energy

        // Name whichever changed more.
        if max(abs(pleasantness), abs(energy)) < 0.5 { return "Holds steady" }
        if abs(pleasantness) >= abs(energy) {
            return pleasantness > 0 ? "A little brighter" : "A little heavier"
        }
        return energy > 0 ? "A little more energy" : "A little calmer"
    }
}
