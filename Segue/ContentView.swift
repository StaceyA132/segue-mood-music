import SwiftUI

/// A simple screen for trying out the song picker.
/// The real design replaces it in step 3.
struct ContentView: View {
    @State private var songs: [Song] = []
    @State private var start = MoodPoint(pleasantness: 2, energy: 2.5)
    @State private var destination = Destination.lift
    @State private var journey: [Song] = []
    @State private var couldNotLoad = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    MoodMapView(start: $start, journey: journey)
                        .frame(height: 260)
                        .padding(.vertical, 8)
                } header: {
                    Text("Where are you now?")
                } footer: {
                    Text("Left is unpleasant, right is pleasant. Bottom is low energy, top is high energy.")
                }

                Section {
                    Picker("Where to?", selection: $destination) {
                        ForEach(Destination.allCases) { Text($0.rawValue).tag($0) }
                    }
                    Button("Try different songs", systemImage: "shuffle", action: rebuild)
                }

                Section("Your journey") {
                    if couldNotLoad {
                        Text("The song list could not be opened. Check songs.json for a typo.")
                    }
                    ForEach(journey) { SongRow(song: $0) }
                }
            }
            .navigationTitle("Segue")
        }
        .task { loadSongs() }
        .onChange(of: start) { rebuild() }
        .onChange(of: destination) { rebuild() }
    }

    private func loadSongs() {
        do {
            songs = try SongLibrary.load()
            rebuild()
        } catch {
            couldNotLoad = true
        }
    }

    private func rebuild() {
        journey = JourneyBuilder(songs: songs)
            .journey(from: start, to: destination.end(from: start))
    }
}

private struct SongRow: View {
    let song: Song

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(song.title).font(.headline)
                Text(song.artist).foregroundStyle(.secondary)
                Text(song.feelings.joined(separator: ", "))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if let url = song.appleMusicSearchURL {
                Link(destination: url) {
                    Image(systemName: "arrow.up.forward.app")
                }
                .accessibilityLabel("Open \(song.title) in Apple Music")
            }
        }
    }
}

#Preview {
    ContentView()
}
