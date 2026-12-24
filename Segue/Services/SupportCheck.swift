import Foundation

/// Looks for clear signs that someone may hurt themselves.
///
/// This runs before the AI, so it works on every phone. A short list can't catch
/// everything, which is why the AI is asked the same question afterwards.
enum SupportCheck {
    private static let phrases = [
        "kill myself", "killing myself", "end my life", "ending my life", "take my own life",
        "end it all", "want to die", "wanna die", "wish i was dead", "wish i were dead",
        "better off dead", "better off without me", "suicide", "suicidal",
        "hurt myself", "hurting myself", "harm myself", "self harm", "cut myself", "cutting myself",
        "dont want to be alive", "dont want to live", "dont want to wake up",
        "no reason to live", "nothing to live for", "kms",
    ]

    static func needsSupport(_ text: String) -> Bool {
        // Spaces on both ends make sure only whole words match.
        let words = " " + TextTidier.words(in: text).joined(separator: " ") + " "
        return phrases.contains { words.contains(" \($0) ") }
    }
}
