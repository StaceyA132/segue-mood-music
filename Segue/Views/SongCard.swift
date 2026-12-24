import SwiftUI

struct SongCard: View {
    let song: Song
    let reason: String
    let isSaved: Bool
    let isCurrent: Bool
    let onSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VinylView(song: song, isPlaying: isCurrent)
                .frame(maxWidth: .infinity)

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(song.title)
                        .font(.title2.bold())
                    Text(song.artist)
                        .foregroundStyle(Afterglow.mutedText)
                }
                Spacer()
                Button(action: onSave) {
                    Image(systemName: isSaved ? "heart.fill" : "heart")
                        .font(.title2)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(isSaved ? "Remove \(song.title) from favorites" : "Save \(song.title) to favorites")
            }

            Text(reason)
                .font(.callout)

            if let url = song.appleMusicSearchURL {
                Link(destination: url) {
                    Label("Open in Apple Music", systemImage: "arrow.up.forward.app")
                        .frame(minHeight: 44)
                }
                .font(.callout.weight(.semibold))
            }
        }
        .foregroundStyle(Afterglow.text)
        .afterglowCard()
    }
}
