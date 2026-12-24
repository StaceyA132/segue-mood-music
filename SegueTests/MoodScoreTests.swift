import Foundation
import Testing
@testable import Segue

/// One sentence from test-feelings.json and where people put it on the map.
///
/// "draft" is a first guess, not a real person's rating. Once anyone else has
/// rated a sentence, the draft is ignored:
/// "ratings": { "draft": {...}, "ash": { "pleasantness": 4, "energy": 3 } }
struct TestFeeling: Decodable, Sendable {
    let text: String
    let ratings: [String: MoodPoint]

    var humanRatings: [MoodPoint] {
        ratings.filter { $0.key != "draft" }.map(\.value)
    }

    var expected: MoodPoint {
        let points = humanRatings.isEmpty ? Array(ratings.values) : humanRatings
        let count = Double(max(points.count, 1))
        let pleasantness: Double = points.map(\.pleasantness).reduce(0, +) / count
        let energy: Double = points.map(\.energy).reduce(0, +) / count
        return MoodPoint(pleasantness: pleasantness, energy: energy)
    }

    static func loadAll() throws -> [TestFeeling] {
        let url = try #require(Bundle(for: BundleMarker.self).url(forResource: "test-feelings", withExtension: "json"))
        return try JSONDecoder().decode([TestFeeling].self, from: Data(contentsOf: url))
    }

    private final class BundleMarker {}
}

struct MoodScoreTests {
    private let middle = MoodPoint(pleasantness: 5, energy: 5)

    /// Scores 10 of the 50 sentences so the tests stay quick.
    /// Change this to true for the full score, such as before updating the README.
    private let scoresAllFifty = false

    @Test func thereAreFiftyFeelings() throws {
        let feelings = try TestFeeling.loadAll()
        #expect(feelings.count == 50)
        #expect(Set(feelings.map(\.text)).count == 50)
    }

    /// Prints a score card. Look for "MOOD SCORE" in Xcode's console.
    /// The score is the average distance from the expected spot, so lower is better.
    @Test(.enabled(if: AIMoodReader.isReady, "Turn on Apple Intelligence to score the AI"))
    func scoreTheAI() async throws {
        let allFeelings = try TestFeeling.loadAll()
        let feelings = scoresAllFifty
            ? allFeelings
            : allFeelings.enumerated().filter { $0.offset % 5 == 0 }.map(\.element)
        var aiMisses: [Double] = []
        var wordMisses: [Double] = []
        var middleMisses: [Double] = []
        var notes: [String] = []

        for feeling in feelings {
            let expected = feeling.expected
            middleMisses.append(middle.distance(to: expected))

            // Finding nothing counts as guessing the middle of the map.
            let wordGuess = WordMoodReader().read(feeling.text)?.mood ?? middle
            wordMisses.append(wordGuess.distance(to: expected))

            var aiGuess = middle
            do {
                switch try await AIMoodReader().read(feeling.text) {
                case .mood(let reading):
                    aiGuess = reading.mood
                case .needsSupport:
                    notes.append("Wrongly showed support: \(feeling.text)")
                case .unclear:
                    notes.append("No answer: \(feeling.text)")
                }
            } catch {
                notes.append("AI error: \(feeling.text)")
            }
            let miss = aiGuess.distance(to: expected)
            aiMisses.append(miss)
            if miss > 3 {
                notes.append("Off by \(rounded(miss)): \(feeling.text)")
            }
        }

        let ratedByPeople = feelings.filter { !$0.humanRatings.isEmpty }.count
        print("""

            ===== MOOD SCORE (average miss, lower is better) =====
            AI:                  \(rounded(average(aiMisses)))
            Word list:           \(rounded(average(wordMisses)))
            Always the middle:   \(rounded(average(middleMisses)))
            Sentences scored:    \(feelings.count) of \(allFeelings.count)
            Rated by people:     \(ratedByPeople) of \(feelings.count)
            \(notes.joined(separator: "\n"))
            ======================================================

            """)

        #expect(average(aiMisses) < average(middleMisses), "The AI should beat guessing the middle every time")
    }

    private func average(_ numbers: [Double]) -> Double {
        numbers.reduce(0, +) / Double(max(numbers.count, 1))
    }

    private func rounded(_ number: Double) -> String {
        String(format: "%.1f", number)
    }
}
