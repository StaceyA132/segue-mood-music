import Foundation

/// A playlist that moves from one mood to another.
struct Journey: Hashable, Identifiable, Sendable {
    let id = UUID()
    let feelings: [String]
    let destination: Destination
    var songs: [Song]
}
