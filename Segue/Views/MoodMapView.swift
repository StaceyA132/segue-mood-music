import SwiftUI

/// The mood map. Tap or drag to say where you are.
struct MoodMapView: View {
    @Binding var mood: MoodPoint

    var body: some View {
        VStack(spacing: 8) {
            Text("High energy")
            map
                .frame(height: 220)
            HStack {
                Text("Unpleasant")
                Spacer()
                Text("Low energy")
                Spacer()
                Text("Pleasant")
            }
        }
        .font(.footnote)
        .foregroundStyle(Afterglow.mutedText)
        .accessibilityElement()
        .accessibilityLabel("Mood map")
        .accessibilityValue(
            "Pleasantness \(Int(mood.pleasantness.rounded())) of 10, energy \(Int(mood.energy.rounded())) of 10"
        )
        .accessibilityActions {
            Button("More pleasant") { move(pleasantness: 1, energy: 0) }
            Button("Less pleasant") { move(pleasantness: -1, energy: 0) }
            Button("More energy") { move(pleasantness: 0, energy: 1) }
            Button("Less energy") { move(pleasantness: 0, energy: -1) }
        }
    }

    private var map: some View {
        GeometryReader { proxy in
            let size = proxy.size

            ZStack {
                colors
                Circle()
                    .fill(Afterglow.color(for: mood))
                    .strokeBorder(Color.white, lineWidth: 3)
                    .frame(width: 32, height: 32)
                    .shadow(color: .black.opacity(0.4), radius: 6)
                    .position(spot(for: mood, in: size))
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { mood = moodPoint(at: $0.location, in: size) }
            )
        }
        .clipShape(RoundedRectangle(cornerRadius: Afterglow.cornerRadius))
    }

    /// Paints the map with small squares of each mood's color.
    private var colors: some View {
        Canvas { context, size in
            let steps = 24
            let width = Double(size.width) / Double(steps)
            let height = Double(size.height) / Double(steps)

            for column in 0..<steps {
                for row in 0..<steps {
                    let pleasantness: Double = (Double(column) + 0.5) / Double(steps) * 10
                    let energy: Double = 10 - (Double(row) + 0.5) / Double(steps) * 10
                    let square = CGRect(
                        x: Double(column) * width,
                        y: Double(row) * height,
                        width: width + 1, // overlap a little, so no gaps show
                        height: height + 1
                    )
                    let color = Afterglow.color(for: MoodPoint(pleasantness: pleasantness, energy: energy))
                    context.fill(Path(square), with: .color(color.opacity(0.75)))
                }
            }
        }
    }

    private func move(pleasantness: Double, energy: Double) {
        mood = MoodPoint(pleasantness: mood.pleasantness + pleasantness, energy: mood.energy + energy)
    }

    // Screens count down from the top, but energy should go up.
    private func spot(for mood: MoodPoint, in size: CGSize) -> CGPoint {
        let across: Double = mood.pleasantness / 10
        let down: Double = 1 - mood.energy / 10
        return CGPoint(x: across * Double(size.width), y: down * Double(size.height))
    }

    private func moodPoint(at point: CGPoint, in size: CGSize) -> MoodPoint {
        let width = max(Double(size.width), 1)
        let height = max(Double(size.height), 1)
        let across: Double = Double(point.x) / width
        let up: Double = 1 - Double(point.y) / height
        return MoodPoint(pleasantness: across * 10, energy: up * 10)
    }
}
