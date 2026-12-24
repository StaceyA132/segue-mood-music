import SwiftData
import SwiftUI

/// The first screen: say how you feel and where you want to go.
struct ContentView: View {
    private enum Notice {
        case needsSupport
        case unclear
    }

    @State private var library: [Song] = []
    @State private var couldNotLoad = false

    @State private var typedFeeling = ""
    @State private var mapMood = MoodPoint(pleasantness: 5, energy: 5)
    @State private var usesMap = false
    @State private var showsMap = false
    @State private var destination = Destination.lift

    @State private var notice: Notice?
    @State private var isReading = false
    @State private var journey: Journey?
    @FocusState private var isTyping: Bool

    private var hasTyped: Bool {
        !typedFeeling.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if notice == .needsSupport {
                        SupportCard {
                            typedFeeling = ""
                            notice = nil
                        }
                    } else {
                        questions
                    }
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .foregroundStyle(Afterglow.text)
            .background { GlowBackground(mood: mapMood) }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        SavedView(library: library)
                    } label: {
                        Label("Favorites", systemImage: "heart")
                    }
                }
            }
            .navigationDestination(item: $journey) { journey in
                JourneyView(library: library, journey: journey)
            }
        }
        .tint(Afterglow.text)
        .preferredColorScheme(.dark)
        .task { loadLibrary() }
        // Whatever they used last, typing or the map, is what counts.
        .onChange(of: typedFeeling) {
            usesMap = false
            notice = nil
        }
    }

    @ViewBuilder private var questions: some View {
        Text("How are you feeling?")
            .font(.system(.largeTitle, design: .rounded, weight: .bold))
            .accessibilityAddTraits(.isHeader)

        TextField(
            "Your feeling",
            text: $typedFeeling,
            prompt: Text("Tired but kind of hopeful").foregroundStyle(Afterglow.mutedText),
            axis: .vertical
        )
        .font(.title3)
        .lineLimit(2...6)
        .focused($isTyping)
        .afterglowCard()

        if notice == .unclear {
            Text("I couldn't tell from that. Try a few more words, or tap the map.")
        }

        DisclosureGroup("Or show me on the map", isExpanded: $showsMap) {
            MoodMapView(mood: Binding(
                get: { mapMood },
                set: { newMood in
                    mapMood = newMood
                    usesMap = true
                    notice = nil
                    isTyping = false
                }
            ))
            .padding(.top, 12)
        }

        VStack(alignment: .leading, spacing: 12) {
            Text("Where to?")
                .font(.headline)
            ForEach(Destination.allCases) { destinationButton($0) }
        }

        if couldNotLoad {
            Text("The song list could not be opened. Check songs.json for a typo.")
        }

        Button(action: start) {
            if isReading {
                ProgressView().tint(Afterglow.background)
            } else {
                Text("Take me there")
            }
        }
        .buttonStyle(AfterglowButtonStyle())
        .disabled(isReading || library.isEmpty || !(hasTyped || usesMap))
    }

    private func destinationButton(_ option: Destination) -> some View {
        let isChosen = option == destination

        return Button {
            destination = option
        } label: {
            HStack {
                Label(option.rawValue, systemImage: option.symbolName)
                Spacer()
                if isChosen { Image(systemName: "checkmark") }
            }
            .font(.body.weight(isChosen ? .semibold : .regular))
            .padding(.horizontal, 20)
            .frame(minHeight: 52)
            .background(Afterglow.card, in: Capsule())
            .overlay {
                Capsule().strokeBorder(Afterglow.text, lineWidth: isChosen ? 2 : 0)
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }

    private func start() {
        isTyping = false
        if usesMap {
            beginJourney(from: mapMood, feelings: [])
            return
        }

        isReading = true
        Task {
            let result = await MoodReader().read(typedFeeling)
            isReading = false
            switch result {
            case .mood(let reading):
                mapMood = reading.mood
                beginJourney(from: reading.mood, feelings: reading.feelings)
            case .needsSupport:
                notice = .needsSupport
            case .unclear:
                notice = .unclear
                showsMap = true
            }
        }
    }

    private func beginJourney(from mood: MoodPoint, feelings: [String]) {
        let end = destination.end(from: mood)
        journey = Journey(
            feelings: feelings,
            destination: destination,
            songs: JourneyBuilder(songs: library).journey(from: mood, to: end)
        )
    }

    private func loadLibrary() {
        do {
            library = try SongLibrary.load()
        } catch {
            couldNotLoad = true
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: SavedSong.self, inMemory: true)
}
