import Foundation
import Testing
@testable import Segue

struct SupportCheckTests {
    @Test(arguments: [
        "I want to die",
        "i don't want to be alive anymore",
        "Sometimes I think about suicide.",
        "they'd be better off without me",
    ])
    func noticesDanger(text: String) async {
        #expect(SupportCheck.needsSupport(text))
        #expect(await MoodReader().read(text) == .needsSupport)
    }

    @Test(arguments: [
        "I'm dead tired",
        "this exam is killing me",
        "I'm dying to see them play live",
        "so sad today",
    ])
    func ignoresEverydaySayings(text: String) {
        #expect(!SupportCheck.needsSupport(text))
    }
}

struct WordMoodReaderTests {
    let reader = WordMoodReader()

    @Test func findsFeelingWords() throws {
        let reading = try #require(reader.read("I'm SO tired... and sad"))
        #expect(reading.feelings == ["tired", "sad"])
        #expect(reading.mood.pleasantness < 4)
        #expect(reading.mood.energy < 4)
    }

    @Test func understandsNot() throws {
        let reading = try #require(reader.read("not happy"))
        #expect(reading.mood.pleasantness < 5)
    }

    @Test func noticesWhereTheyWantToGo() throws {
        let calm = try #require(reader.read("anxious, help me calm down"))
        let lift = try #require(reader.read("sad, cheer me up"))
        let neither = try #require(reader.read("sad"))
        #expect(calm.destination == .calm)
        #expect(lift.destination == .lift)
        #expect(neither.destination == nil)
    }

    @Test func admitsWhenItDoesNotKnow() {
        #expect(reader.read("purple elephants") == nil)
    }
}

struct MoodReaderTests {
    @Test func emptyTextIsUnclear() async {
        #expect(await MoodReader().read("  \n ") == .unclear)
    }
}
