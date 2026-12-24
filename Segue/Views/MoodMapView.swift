import SwiftUI

/// The mood map. Tap or drag to say where you are.
struct MoodMapView: View {
    @Binding var start: MoodPoint
    let journey: [Song]

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size

            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(.quaternary)

                journeyLine(in: size)
                    .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))

                ForEach(journey) { song in
                    Circle()
                        .fill(Color.accentColor)
                        .frame(width: 10, height: 10)
                        .position(spot(for: song.mood, in: size))
                }

                Circle()
                    .strokeBorder(Color.primary, lineWidth: 3)
                    .frame(width: 28, height: 28)
                    .position(spot(for: start, in: size))
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { start = mood(at: $0.location, in: size) }
            )
        }
        .accessibilityElement()
        .accessibilityLabel("Mood map")
        .accessibilityValue(
            "Pleasantness \(Int(start.pleasantness.rounded())) of 10, energy \(Int(start.energy.rounded())) of 10"
        )
    }

    private func journeyLine(in size: CGSize) -> Path {
        let points: [CGPoint] = journey.map { spot(for: $0.mood, in: size) }
        var path = Path()
        path.addLines(points)
        return path
    }

    // Screens count down from the top, but energy should go up.
    private func spot(for mood: MoodPoint, in size: CGSize) -> CGPoint {
        let across: Double = mood.pleasantness / 10
        let down: Double = 1 - mood.energy / 10
        return CGPoint(x: across * Double(size.width), y: down * Double(size.height))
    }

    private func mood(at point: CGPoint, in size: CGSize) -> MoodPoint {
        let width = max(Double(size.width), 1)
        let height = max(Double(size.height), 1)
        let across: Double = Double(point.x) / width
        let up: Double = 1 - Double(point.y) / height
        return MoodPoint(pleasantness: across * 10, energy: up * 10)
    }
}
