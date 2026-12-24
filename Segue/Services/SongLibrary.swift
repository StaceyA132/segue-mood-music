import Foundation

/// Loads the starter songs that ship inside the app.
nonisolated enum SongLibrary {
    enum LoadError: Error {
        case fileMissing
    }

    static func load(from bundle: Bundle = .main) throws -> [Song] {
        guard let url = bundle.url(forResource: "songs", withExtension: "json") else {
            throw LoadError.fileMissing
        }
        return try JSONDecoder().decode([Song].self, from: Data(contentsOf: url))
    }
}
