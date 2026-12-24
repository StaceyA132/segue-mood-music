import SwiftUI

/// A simple screen for trying out the mood reader and the song picker.
/// The real design replaces it in step 3.
struct ContentView: View {
    @State private var songs: [Song] = []
    @State private var start = MoodPoint(pleasantness: 2, energy: 2.5)
    @State private var destination = Destination.lift
    @State private var journey: [Song] = []
    @State private var couldNotLoad = false

    @State private var typedFeeling = ""
    @State private var result: MoodResult?
    @State private var isReading = false
    @FocusState private var isTyping: Bool

    var body: some View {
        NavigationStack {
            List {
                feelingSection

                if result == .needsSupport {
                    Section { SupportCard { result = nil } }
                } else {
                    mapSection
                    destinationSection
                    journeySection
                }
            }
            .scrollDismissesKeyboard(.immediately)
            .navigationTitle("Segue")
        }
        .task { loadSongs() }
        .onChange(of: start) { rebuild() }
        .onChange(of: destination) { rebuild() }
    }

    private var feelingSection: some View {
        Section("How do you feel?") {
            TextField("Tired but kind of hopeful", text: $typedFeeling, axis: .vertical)
                .focused($isTyping)
            Button(action: readFeeling) {
                if isReading {
                    ProgressView()
                } else {
                    Label("Find my mood", systemImage: "sparkles")
                }
            }
            .disabled(isReading || typedFeeling.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

            if case .mood(let reading) = result {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Sounds like: \(reading.feelings.joined(separator: ", "))")
                    Text(reading.source == .ai ? "Read by Apple's on-device AI" : "Read by the backup word list")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            } else if result == .unclear {
                Text("I couldn't tell from that. Try a few more words, or tap the map.")
            }
        }
    }

    private var mapSection: some View {
        Section {
            MoodMapView(start: $start, journey: journey)
                .frame(height: 260)
                .padding(.vertical, 8)
        } header: {
            Text("Where are you now?")
        } footer: {
            Text("Left is unpleasant, right is pleasant. Bottom is low energy, top is high energy.")
        }
    }

    private var destinationSection: some View {
        Section {
            Picker("Where to?", selection: $destination) {
                ForEach(Destination.allCases) { Text($0.rawValue).tag($0) }
            }
            Button("Try different songs", systemImage: "shuffle", action: rebuild)
        }
    }

    private var journeySection: some View {
        Section("Your journey") {
            if couldNotLoad {
                Text("The song list could not be opened. Check songs.json for a typo.")
            }
            ForEach(journey) { SongRow(song: $0) }
        }
    }

    private func readFeeling() {
        // Close the keyboard so it doesn't cover the map and songs.
        isTyping = false
        isReading = true
        Task {
            let newResult = await MoodReader().read(typedFeeling)
            if case .mood(let reading) = newResult {
                start = reading.mood
                destination = reading.destination ?? destination
            }
            result = newResult
            isReading = false
        }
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
