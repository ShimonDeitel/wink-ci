import Foundation

struct InsideJoke: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var story: String
    var withWhom: String
    var timesRevealed: Int
    var createdDate: Date

    init(
        id: UUID = UUID(),
        title: String,
        story: String,
        withWhom: String = "",
        timesRevealed: Int = 0,
        createdDate: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.story = story
        self.withWhom = withWhom
        self.timesRevealed = timesRevealed
        self.createdDate = createdDate
    }
}
