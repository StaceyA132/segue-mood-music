import SwiftData
import SwiftUI

/// The mood diary: a week of journeys, drawn as a constellation.
struct SkyView: View {
    let library: [Song]

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SavedJourney.date) private var allJourneys: [SavedJourney]

    @State private var week = SkyWeek(containing: .now)
    @State private var selectedID: UUID?
    @State private var replay: Journey?
    @State private var asksToDeleteAll = false

    private var journeys: [SavedJourney] {
        guard let week else { return [] }
        return allJourneys.filter { week.contains($0.date) }
    }

    var body: some View {
        ScrollViewReader { scroller in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    weekPicker

                    if let week {
                        ConstellationView(week: week, journeys: journeys, selectedID: selectedID) { id in
                            selectedID = id
                            withAnimation { scroller.scrollTo(id, anchor: .center) }
                        }
                    }

                    Text(summary)
                        .font(.headline)

                    ForEach(journeys.reversed()) { row(for: $0).id($0.journeyID) }
                }
                .padding(20)
            }
        }
        .foregroundStyle(Afterglow.text)
        .background { Afterglow.background.ignoresSafeArea() }
        .navigationTitle("Your sky")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { menu }
        .navigationDestination(item: $replay) { journey in
            JourneyView(library: library, journey: journey)
        }
        .confirmationDialog(
            "Delete your whole sky?",
            isPresented: $asksToDeleteAll,
            titleVisibility: .visible
        ) {
            Button("Delete every mood", role: .destructive) {
                for saved in allJourneys { modelContext.delete(saved) }
            }
        } message: {
            Text("This can't be undone. Your favorite songs will stay.")
        }
    }

    // MARK: Week

    private var weekPicker: some View {
        HStack {
            Button { changeWeek(by: -1) } label: {
                Image(systemName: "chevron.left").frame(width: 44, height: 44)
            }
            .accessibilityLabel("Previous week")

            Spacer()
            Text(weekName).font(.headline)
            Spacer()

            Button { changeWeek(by: 1) } label: {
                Image(systemName: "chevron.right").frame(width: 44, height: 44)
            }
            .accessibilityLabel("Next week")
            .disabled(isThisWeek)
            .opacity(isThisWeek ? 0.3 : 1)
        }
    }

    private var isThisWeek: Bool { week?.contains(.now) ?? true }

    private var weekName: String {
        guard let week, !isThisWeek else { return "This week" }
        let lastDay = week.days.last ?? week.interval.start
        return (week.interval.start..<lastDay).formatted(.interval.month(.abbreviated).day())
    }

    private func changeWeek(by count: Int) {
        selectedID = nil
        withAnimation { week = week?.moved(by: count) }
    }

    private var summary: String {
        guard let brightest = journeys.max(by: { $0.pleasantness < $1.pleasantness }) else {
            return isThisWeek
                ? "No stars yet this week. Each journey you start adds one."
                : "No stars this week."
        }
        guard journeys.count > 1 else { return "1 journey" }
        let day = brightest.date.formatted(.dateTime.weekday(.wide))
        return "\(journeys.count) journeys. Your brightest star was on \(day)."
    }

    // MARK: Rows

    private func row(for saved: SavedJourney) -> some View {
        let isSelected = saved.journeyID == selectedID
        let feelings = saved.feelings.isEmpty ? "Picked on the map" : saved.feelings.formatted(.list(type: .and))

        return HStack(spacing: 14) {
            Circle()
                .fill(Afterglow.color(for: saved.mood))
                .frame(width: 18, height: 18)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(feelings).font(.headline)
                Text("\(saved.date.formatted(.dateTime.weekday(.wide).hour().minute())) · \(saved.destinationName)")
                    .font(.subheadline)
                    .foregroundStyle(Afterglow.mutedText)
            }
            Spacer()

            Menu {
                Button("Play it again", systemImage: "arrow.counterclockwise") {
                    replay = saved.replay(from: library)
                }
                Button("Delete", systemImage: "trash", role: .destructive) {
                    modelContext.delete(saved)
                }
            } label: {
                Image(systemName: "ellipsis").frame(width: 44, height: 44)
            }
            .accessibilityLabel("Options for \(feelings)")
        }
        .afterglowCard()
        .overlay {
            RoundedRectangle(cornerRadius: Afterglow.cornerRadius)
                .strokeBorder(Afterglow.color(for: saved.mood), lineWidth: isSelected ? 2 : 0)
        }
    }

    // MARK: Menu

    private var menu: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                #if DEBUG
                Button("Add sample stars", systemImage: "sparkles", action: addSampleStars)
                #endif
                Button("Delete all", systemImage: "trash", role: .destructive) { asksToDeleteAll = true }
                    .disabled(allJourneys.isEmpty)
            } label: {
                Label("Options", systemImage: "ellipsis")
            }
        }
    }

    #if DEBUG
    /// Fills last week and this week with made-up moods, for trying out the design.
    /// It isn't part of the App Store version of the app.
    private func addSampleStars() {
        let samples: [(hoursAgo: Double, mood: MoodPoint, feelings: [String], destination: Destination)] = [
            (2, MoodPoint(pleasantness: 8, energy: 6), ["proud", "excited"], .stay),
            (21, MoodPoint(pleasantness: 4.5, energy: 3), ["tired", "hopeful"], .lift),
            (47, MoodPoint(pleasantness: 2, energy: 7.5), ["stressed"], .calm),
            (70, MoodPoint(pleasantness: 6.5, energy: 4), ["content"], .stay),
            (98, MoodPoint(pleasantness: 9, energy: 8.5), ["thrilled"], .stay),
            (121, MoodPoint(pleasantness: 2, energy: 2), ["lonely"], .lift),
            (146, MoodPoint(pleasantness: 7.5, energy: 2), ["peaceful"], .stay),
            (173, MoodPoint(pleasantness: 3, energy: 5), ["restless"], .calm),
            (199, MoodPoint(pleasantness: 6, energy: 6.5), ["determined"], .lift),
        ]
        for sample in samples {
            let songs = JourneyBuilder(songs: library)
                .journey(from: sample.mood, to: sample.destination.end(from: sample.mood))
            let journey = Journey(feelings: sample.feelings, destination: sample.destination, songs: songs)
            let date = Date.now.addingTimeInterval(-sample.hoursAgo * 3600)
            modelContext.insert(SavedJourney(journey: journey, start: sample.mood, date: date))
        }
    }
    #endif
}
