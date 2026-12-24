import SwiftData
import SwiftUI

/// One journey: the curve on top, then a card to swipe for each song.
struct JourneyView: View {
    let library: [Song]
    @State var journey: Journey
    @State private var currentIndex: Int? = 0

    @Environment(\.modelContext) private var modelContext
    @Query private var savedSongs: [SavedSong]

    private var index: Int { currentIndex ?? 0 }

    private var currentMood: MoodPoint {
        journey.songs.indices.contains(index)
            ? journey.songs[index].mood
            : MoodPoint(pleasantness: 5, energy: 5)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if !journey.feelings.isEmpty {
                    Text("Sounds like \(journey.feelings.formatted(.list(type: .and)))")
                        .font(.title3.weight(.semibold))
                        .padding(.horizontal, 20)
                }

                JourneyCurveView(songs: journey.songs, currentIndex: index) { newIndex in
                    withAnimation { currentIndex = newIndex }
                }

                cards
                nudges
            }
            .padding(.vertical, 12)
        }
        .foregroundStyle(Afterglow.text)
        .background { GlowBackground(mood: currentMood) }
        .navigationTitle(journey.destination.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: index)
        .onChange(of: journey.songs) { updateDiary() }
    }

    private var cards: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: 12) {
                ForEach(journey.songs.indices, id: \.self) { index in
                    let song = journey.songs[index]
                    SongCard(
                        song: song,
                        reason: SongReason.text(for: index, in: journey),
                        isSaved: savedSongs.contains { $0.songID == song.id },
                        isCurrent: index == self.index,
                        onSave: { toggleSaved(song) }
                    )
                    .containerRelativeFrame(.horizontal)
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, 20, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $currentIndex)
        .scrollIndicators(.hidden)
    }

    private var nudges: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Not quite?")
                .font(.headline)
            // Stacks the buttons when large text makes the row too wide.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 6) { nudgeButtons }
                VStack(alignment: .leading) { nudgeButtons }
            }
        }
        .padding(.horizontal, 20)
    }

    private var nudgeButtons: some View {
        ForEach(Nudge.allCases) { nudge in
            Button {
                withAnimation {
                    journey = JourneyEditor(library: library).nudge(journey, at: index, nudge)
                }
            } label: {
                Label(nudge.rawValue, systemImage: nudge.symbolName)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .padding(.horizontal, 10)
                    .frame(minHeight: 44)
                    .background(Afterglow.card, in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    /// Keeps the diary up to date after a "not quite" tap. Replays aren't in the diary.
    private func updateDiary() {
        let id = journey.id
        let search = FetchDescriptor<SavedJourney>(predicate: #Predicate { $0.journeyID == id })
        guard let saved = try? modelContext.fetch(search).first else { return }
        saved.songIDs = journey.songs.map(\.id)
    }

    private func toggleSaved(_ song: Song) {
        if let saved = savedSongs.first(where: { $0.songID == song.id }) {
            modelContext.delete(saved)
        } else {
            modelContext.insert(SavedSong(songID: song.id))
        }
    }
}
