import Foundation
import FoundationModels

/// Turns typed feelings into a spot on the mood map.
///
/// 1. Check for signs that the person may be in danger.
/// 2. Ask Apple's on-device AI. The text never leaves the phone.
/// 3. If the AI can't answer, look for feeling words instead.
struct MoodReader: Sendable {
    static let maxCharacters = 500

    func read(_ text: String) async -> MoodResult {
        let text = String(text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(Self.maxCharacters))
        guard !text.isEmpty else { return .unclear }

        if SupportCheck.needsSupport(text) { return .needsSupport }

        if AIMoodReader.isReady {
            do {
                return try await AIMoodReader().read(text)
            } catch LanguageModelSession.GenerationError.guardrailViolation {
                // Apple's safety check stopped this text. Self-harm is one reason it does,
                // so show support. The card has a button for anyone who's fine.
                return .needsSupport
            } catch {
                // Anything else, such as an unsupported language: use the word list below.
            }
        }

        if let reading = WordMoodReader().read(text) { return .mood(reading) }
        return .unclear
    }
}
