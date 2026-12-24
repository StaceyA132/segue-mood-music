import SwiftUI

/// A record in its sleeve. When its card is showing, it slides out and spins.
///
/// The sleeve is drawn from the song's title and mood color.
/// Step 4 can swap in the real album cover from MusicKit.
struct VinylView: View {
    let song: Song
    let isPlaying: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let sleeveSize: CGFloat = 176
    private let recordSize: CGFloat = 166
    private let slideDistance: CGFloat = 92

    private var color: Color { Afterglow.color(for: song.mood) }

    var body: some View {
        ZStack(alignment: .leading) {
            record
                .frame(width: recordSize, height: recordSize)
                .offset(x: isPlaying ? slideDistance : 8)
            sleeve
                .frame(width: sleeveSize, height: sleeveSize)
        }
        .frame(width: recordSize + slideDistance, height: sleeveSize, alignment: .leading)
        .background {
            Circle()
                .fill(color)
                .blur(radius: 50)
                .opacity(0.45)
        }
        .animation(reduceMotion ? nil : .spring(duration: 0.8), value: isPlaying)
        // The title and artist are already read out from the card below.
        .accessibilityHidden(true)
    }

    // MARK: Sleeve

    private var sleeve: some View {
        VStack(alignment: .leading, spacing: 4) {
            Spacer()
            Text(song.title)
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .lineLimit(3)
                .minimumScaleFactor(0.6)
            Text(song.artist)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .foregroundStyle(Afterglow.background)
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background {
            ZStack {
                color
                LinearGradient(
                    colors: [.white.opacity(0.35), .clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .shadow(color: .black.opacity(0.45), radius: 8, x: 5)
    }

    // MARK: Record

    private var record: some View {
        ZStack {
            Circle()
                .fill(Color(white: 0.05))
            grooves
            shine
            spinningLabel
            Circle()
                .fill(Afterglow.background)
                .frame(width: 7, height: 7)
        }
    }

    private var grooves: some View {
        ForEach(0..<9, id: \.self) { ring in
            Circle()
                .stroke(Color.white.opacity(ring.isMultiple(of: 3) ? 0.16 : 0.07), lineWidth: 1)
                .scaleEffect(0.96 - CGFloat(ring) * 0.06)
        }
    }

    /// Light on a record stays still while the record turns, so this doesn't spin.
    private var shine: some View {
        Circle()
            .fill(AngularGradient(
                colors: [
                    .clear, .white.opacity(0.22), .clear, .clear,
                    .clear, .white.opacity(0.22), .clear, .clear, .clear,
                ],
                center: .center
            ))
    }

    private var spinningLabel: some View {
        TimelineView(.animation(paused: !isPlaying || reduceMotion)) { timeline in
            label.rotationEffect(angle(at: timeline.date))
        }
    }

    private var label: some View {
        ZStack {
            Circle()
                .fill(color)
            VStack(spacing: 16) {
                Text(song.title)
                Text(song.artist)
            }
            .font(.system(size: 7, weight: .bold, design: .rounded))
            .lineLimit(1)
            .foregroundStyle(Afterglow.background)
            .frame(width: 46)
        }
        .frame(width: 62, height: 62)
    }

    /// One turn every 6 seconds. That's slower than a real record, so it feels calm.
    private func angle(at date: Date) -> Angle {
        guard !reduceMotion else { return .zero }
        let secondsPerTurn = 6.0
        let progress = date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: secondsPerTurn)
        return .degrees(progress / secondsPerTurn * 360)
    }
}
