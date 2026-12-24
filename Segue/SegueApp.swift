import SwiftData
import SwiftUI

@main
struct SegueApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [SavedSong.self, SavedJourney.self])
    }
}
