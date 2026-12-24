import Foundation

/// The backup for phones without Apple Intelligence.
///
/// It averages the feeling words it recognizes. It misses jokes and anything
/// said indirectly, so it's also the simple version the AI has to beat.
struct WordMoodReader: Sendable {
    func read(_ text: String) -> MoodReading? {
        let words = TextTidier.words(in: text)
        var spots: [MoodPoint] = []
        var feelings: [String] = []

        for (index, word) in words.enumerated() {
            guard let spot = Self.spots[word] else { continue }

            // "Not happy" should land on the unpleasant side.
            let wordsBefore = words[max(0, index - 2)..<index]
            let isFlipped = wordsBefore.contains { Self.negatives.contains($0) }
            spots.append(isFlipped ? MoodPoint(pleasantness: 10 - spot.pleasantness, energy: spot.energy) : spot)

            let feeling = isFlipped ? "not \(word)" : word
            if !feelings.contains(feeling) { feelings.append(feeling) }
        }

        guard !spots.isEmpty else { return nil }
        let count = Double(spots.count)
        let pleasantness: Double = spots.map(\.pleasantness).reduce(0, +) / count
        let energy: Double = spots.map(\.energy).reduce(0, +) / count

        return MoodReading(
            mood: MoodPoint(pleasantness: pleasantness, energy: energy),
            feelings: Array(feelings.prefix(3)),
            destination: destination(in: words),
            source: .wordList
        )
    }

    private func destination(in words: [String]) -> Destination? {
        let text = " " + words.joined(separator: " ") + " "
        func mentions(_ phrases: [String]) -> Bool {
            phrases.contains { text.contains(" \($0) ") }
        }
        if mentions(["calm down", "calm me", "need to relax", "want to relax", "help me sleep", "wind down"]) {
            return .calm
        }
        if mentions(["cheer me up", "cheer up", "feel better", "lift me", "feel happy", "feel okay", "pump me up"]) {
            return .lift
        }
        return nil
    }

    private static let negatives: Set<String> = [
        "not", "no", "never", "isnt", "dont", "cant", "wasnt", "arent", "aint", "without",
    ]

    /// Many words share a spot, so they're grouped to keep the list short.
    private static let spots: [String: MoodPoint] = {
        let groups: [(pleasantness: Double, energy: Double, words: String)] = [
            (1, 2, "depressed miserable hopeless heartbroken grieving devastated empty worthless"),
            (2, 2.5, "sad down lonely alone crying cried hurt hurting unhappy blue gloomy lost miss missing"),
            (3, 1.5, "tired exhausted drained sleepy numb burnt burned weak sick meh"),
            (3.5, 2.5, "bored boring dull stuck lazy slow"),
            (1.5, 9, "furious angry rage raging livid mad pissed hate"),
            (2.5, 7, "annoyed frustrated irritated jealous bitter betrayed"),
            (2, 7.5, "anxious stressed panicking panic scared afraid terrified overwhelmed nervous worried tense"),
            (3, 4, "disappointed embarrassed guilty ashamed insecure confused awkward"),
            (4.5, 3, "nostalgic wistful homesick bittersweet pensive thoughtful"),
            (5, 4, "okay ok fine alright neutral normal"),
            (7.5, 2, "calm peaceful relaxed chill cozy content mellow serene comfy rested"),
            (7.5, 4, "hopeful grateful thankful relieved better good loved safe proud"),
            (8, 5, "love romantic crush sweet nice sunny"),
            (8.5, 6.5, "happy glad cheerful great confident playful amazing"),
            (9, 8.5, "excited thrilled ecstatic pumped hyped hype energetic celebrating dancing party joyful"),
            (5.5, 8, "motivated determined driven restless focused"),
        ]
        var result: [String: MoodPoint] = [:]
        for group in groups {
            for word in group.words.split(separator: " ") {
                result[String(word)] = MoodPoint(pleasantness: group.pleasantness, energy: group.energy)
            }
        }
        return result
    }()
}
