import Foundation

enum TextTidier {
    /// Lowercase words without punctuation. "I'm SO tired!" becomes ["im", "so", "tired"].
    static func words(in text: String) -> [String] {
        text.lowercased()
            .replacingOccurrences(of: "'", with: "")
            .replacingOccurrences(of: "’", with: "")
            .split { !$0.isLetter && !$0.isNumber }
            .map { String($0) }
    }
}
