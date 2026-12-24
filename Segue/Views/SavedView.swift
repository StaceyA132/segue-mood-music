import SwiftData
import SwiftUI

struct SavedView: View {
    let library: [Song]

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SavedSong.savedAt, order: .reverse) private var savedSongs: [SavedSong]

    var body: some View {
        Group {
            if savedSongs.isEmpty {
                ContentUnavailableView(
                    "No favorites yet",
                    systemImage: "heart",
                    description: Text("Tap the heart on a song to keep it here.")
                )
            } else {
                List {
                    ForEach(savedSongs) { saved in
                        if let song = library.first(where: { $0.id == saved.songID }) {
                            row(for: song)
                        }
                    }
                    .onDelete { offsets in
                        for offset in offsets { modelContext.delete(savedSongs[offset]) }
                    }
                    .listRowBackground(Afterglow.card)
                }
                .scrollContentBackground(.hidden)
            }
        }
        .background { GlowBackground(mood: MoodPoint(pleasantness: 7, energy: 4)) }
        .navigationTitle("Favorites")
    }

    private func row(for song: Song) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Afterglow.color(for: song.mood))
                .frame(width: 14, height: 14)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(song.title).font(.headline)
                Text(song.artist)
                    .font(.subheadline)
                    .foregroundStyle(Afterglow.mutedText)
            }
            Spacer()
            if let url = song.appleMusicSearchURL {
                Link(destination: url) {
                    Image(systemName: "arrow.up.forward.app")
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Open \(song.title) in Apple Music")
            }
        }
        .foregroundStyle(Afterglow.text)
    }
}
