import Foundation
import Combine

@MainActor
final class WinkStore: ObservableObject {
    @Published private(set) var jokes: [InsideJoke] = []

    static let freeJokeLimit = 3

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.fileURL = dir.appendingPathComponent("wink_data.json")
        if ProcessInfo.processInfo.arguments.contains("-uiTestReset") {
            try? FileManager.default.removeItem(at: fileURL)
        }
        load()
        if jokes.isEmpty {
            seedDefaults()
        }
    }

    private func seedDefaults() {
        jokes = [
            InsideJoke(title: "The parking garage incident", story: "We circled for 40 minutes looking for a spot that was right in front of us the whole time.", withWhom: "Sam"),
            InsideJoke(title: "\"It's fine, it's fine\"", story: "Said right before the tent collapsed on us during the storm.", withWhom: "Jordan")
        ]
        save()
    }

    func canAddJoke(isPro: Bool) -> Bool {
        isPro || jokes.count < Self.freeJokeLimit
    }

    @discardableResult
    func addJoke(title: String, story: String, withWhom: String, isPro: Bool) -> Bool {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedStory = story.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty, !trimmedStory.isEmpty, canAddJoke(isPro: isPro) else { return false }
        jokes.append(InsideJoke(title: trimmedTitle, story: trimmedStory, withWhom: withWhom.trimmingCharacters(in: .whitespacesAndNewlines)))
        save()
        return true
    }

    func updateJoke(_ id: UUID, title: String, story: String, withWhom: String) {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedStory = story.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty, !trimmedStory.isEmpty, let idx = jokes.firstIndex(where: { $0.id == id }) else { return }
        jokes[idx].title = trimmedTitle
        jokes[idx].story = trimmedStory
        jokes[idx].withWhom = withWhom.trimmingCharacters(in: .whitespacesAndNewlines)
        save()
    }

    /// The quirky signature feature: revealing the story via a long-press
    /// "unlock" gesture increments a reveal counter, like re-telling the
    /// joke, and is tracked distinctly from just viewing the title.
    func recordReveal(_ id: UUID) {
        guard let idx = jokes.firstIndex(where: { $0.id == id }) else { return }
        jokes[idx].timesRevealed += 1
        save()
    }

    func deleteJoke(_ id: UUID) {
        jokes.removeAll { $0.id == id }
        save()
    }

    func moveJokes(from source: IndexSet, to destination: Int) {
        jokes.move(fromOffsets: source, toOffset: destination)
        save()
    }

    func joke(_ id: UUID) -> InsideJoke? {
        jokes.first { $0.id == id }
    }

    func deleteAllData() {
        jokes = []
        seedDefaults()
    }

    // MARK: - Persistence

    private struct Snapshot: Codable {
        var jokes: [InsideJoke]
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        if let decoded = try? JSONDecoder().decode(Snapshot.self, from: data) {
            jokes = decoded.jokes
        }
    }

    private func save() {
        let snapshot = Snapshot(jokes: jokes)
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
