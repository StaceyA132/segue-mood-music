import SwiftUI

/// The glowing line across the top of a journey, with one dot per song.
/// Higher means more pleasant, and each dot has its song's mood color.
struct JourneyCurveView: View {
    let songs: [Song]
    let currentIndex: Int
    let onSelect: (Int) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let points = spots(in: proxy.size)

            ZStack {
                curve(through: points)
                    .stroke(gradient, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .blur(radius: 12)
                curve(through: points)
                    .stroke(gradient, style: StrokeStyle(lineWidth: 3, lineCap: .round))

                ForEach(points.indices, id: \.self) { index in
                    Button {
                        onSelect(index)
                    } label: {
                        dot(at: index)
                            .frame(width: 40, height: 56)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Song \(index + 1) of \(songs.count), \(songs[index].title)")
                    .accessibilityAddTraits(index == currentIndex ? .isSelected : [])
                    .position(points[index])
                }
            }
        }
        .frame(height: 150)
    }

    private func dot(at index: Int) -> some View {
        let isCurrent = index == currentIndex
        let diameter: CGFloat = isCurrent ? 20 : 11

        return ZStack {
            if isCurrent { pulse }
            Circle()
                .fill(Afterglow.color(for: songs[index].mood))
                .strokeBorder(Color.white, lineWidth: isCurrent ? 3 : 1.5)
                .frame(width: diameter, height: diameter)
        }
    }

    @ViewBuilder private var pulse: some View {
        let ring = Circle()
            .stroke(Color.white, lineWidth: 2)
            .frame(width: 20, height: 20)

        if reduceMotion {
            ring.scaleEffect(1.5).opacity(0.5)
        } else {
            ring.phaseAnimator([false, true]) { view, isWide in
                view
                    .scaleEffect(isWide ? 1.9 : 1)
                    .opacity(isWide ? 0 : 0.8)
            } animation: { isWide in
                isWide ? .easeOut(duration: 1.4) : nil
            }
        }
    }

    private var gradient: LinearGradient {
        LinearGradient(
            colors: songs.map { Afterglow.color(for: $0.mood) },
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    private func spots(in size: CGSize) -> [CGPoint] {
        let sideRoom = 20.0
        let topRoom = 24.0
        let width: Double = Double(size.width) - sideRoom * 2
        let height: Double = Double(size.height) - topRoom * 2
        let lastIndex = Double(max(songs.count - 1, 1))

        return songs.enumerated().map { index, song in
            let across: Double = Double(index) / lastIndex
            let down: Double = 1 - song.pleasantness / 10
            return CGPoint(x: sideRoom + across * width, y: topRoom + down * height)
        }
    }

    private func curve(through points: [CGPoint]) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: first)
        for (point, next) in zip(points, points.dropFirst()) {
            let middle = (point.x + next.x) / 2
            path.addCurve(
                to: next,
                control1: CGPoint(x: middle, y: point.y),
                control2: CGPoint(x: middle, y: next.y)
            )
        }
        return path
    }
}
