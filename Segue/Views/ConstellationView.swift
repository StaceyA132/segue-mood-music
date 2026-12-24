import SwiftUI

/// A week of moods as stars. Left to right is Sunday to Saturday (or your region's
/// week), higher is more pleasant, and bigger means more energy.
struct ConstellationView: View {
    let week: SkyWeek
    let journeys: [SavedJourney]
    let selectedID: UUID?
    let onSelect: (UUID) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { proxy in
                let size = proxy.size
                let spots = journeys.map { spot(for: $0, in: size) }

                ZStack {
                    BackgroundStars()

                    Path { $0.addLines(spots) }
                        .stroke(Color.white.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [3, 4]))

                    ForEach(Array(zip(journeys, spots)), id: \.0.journeyID) { saved, spot in
                        Button { onSelect(saved.journeyID) } label: {
                            star(for: saved)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(label(for: saved))
                        .position(spot)
                    }
                }
            }
            .frame(height: 280)
            .background {
                LinearGradient(
                    colors: [Color(red: 0.05, green: 0.04, blue: 0.12), Color(red: 0.16, green: 0.12, blue: 0.29)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .clipShape(RoundedRectangle(cornerRadius: Afterglow.cornerRadius))

            HStack(spacing: 0) {
                ForEach(week.days, id: \.self) { day in
                    Text(day.formatted(.dateTime.weekday(.narrow)))
                        .frame(maxWidth: .infinity)
                }
            }
            .font(.footnote)
            .foregroundStyle(Afterglow.mutedText)
            .accessibilityHidden(true)
        }
    }

    private func star(for saved: SavedJourney) -> some View {
        let color = Afterglow.color(for: saved.mood)
        let diameter: CGFloat = 8 + CGFloat(saved.energy)
        let isSelected = saved.journeyID == selectedID

        return ZStack {
            Circle()
                .fill(color)
                .frame(width: diameter * 2.4, height: diameter * 2.4)
                .blur(radius: 8)
                .opacity(0.8)
            Circle()
                .fill(color)
                .frame(width: diameter, height: diameter)
            Circle()
                .fill(Color.white.opacity(0.9))
                .frame(width: diameter * 0.45, height: diameter * 0.45)
            if isSelected {
                Circle()
                    .stroke(Color.white, lineWidth: 2)
                    .frame(width: diameter + 12, height: diameter + 12)
            }
        }
        .animation(reduceMotion ? nil : .spring(duration: 0.3), value: isSelected)
    }

    private func label(for saved: SavedJourney) -> String {
        let day = saved.date.formatted(.dateTime.weekday(.wide))
        let feelings = saved.feelings.isEmpty ? "picked on the map" : saved.feelings.formatted(.list(type: .and))
        return "\(day), \(feelings)"
    }

    private func spot(for saved: SavedJourney, in size: CGSize) -> CGPoint {
        let edge = 28.0
        let across: Double = week.position(of: saved.date) * Double(size.width)
        let down: Double = 1 - saved.pleasantness / 10
        let x: Double = min(max(across, edge), max(Double(size.width) - edge, edge))
        let y: Double = edge + down * max(Double(size.height) - edge * 2, 0)
        return CGPoint(x: x, y: y)
    }
}

/// Tiny stars that never move. A fixed pattern keeps them from jumping around.
private struct BackgroundStars: View {
    var body: some View {
        Canvas { context, size in
            for number in 1...70 {
                let across: Double = (Double(number) * 0.618034).truncatingRemainder(dividingBy: 1)
                let down: Double = (Double(number) * 0.754878).truncatingRemainder(dividingBy: 1)
                let diameter: Double = number.isMultiple(of: 7) ? 2.4 : 1.3
                let star = CGRect(
                    x: across * Double(size.width),
                    y: down * Double(size.height),
                    width: diameter,
                    height: diameter
                )
                let opacity: Double = number.isMultiple(of: 3) ? 0.6 : 0.3
                context.fill(Path(ellipseIn: star), with: .color(.white.opacity(opacity)))
            }
        }
        .accessibilityHidden(true)
    }
}
