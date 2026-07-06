import XCTest
@testable import Wink

final class WinkTests: XCTestCase {

    @MainActor
    private func freshStore() -> WinkStore {
        let store = WinkStore()
        for j in store.jokes { store.deleteJoke(j.id) }
        return store
    }

    @MainActor
    func testAddJokeRespectsFreeLimit() {
        let store = freshStore()
        XCTAssertTrue(store.addJoke(title: "A", story: "story A", withWhom: "", isPro: false))
        XCTAssertTrue(store.addJoke(title: "B", story: "story B", withWhom: "", isPro: false))
        XCTAssertTrue(store.addJoke(title: "C", story: "story C", withWhom: "", isPro: false))
        XCTAssertFalse(store.addJoke(title: "D", story: "story D", withWhom: "", isPro: false))
        XCTAssertTrue(store.addJoke(title: "D", story: "story D", withWhom: "", isPro: true))
    }

    @MainActor
    func testAddJokeRequiresBothTitleAndStory() {
        let store = freshStore()
        XCTAssertFalse(store.addJoke(title: "", story: "story", withWhom: "", isPro: false))
        XCTAssertFalse(store.addJoke(title: "Title", story: "", withWhom: "", isPro: false))
    }

    @MainActor
    func testRecordRevealIncrementsCount() {
        let store = freshStore()
        store.addJoke(title: "Joke", story: "Story", withWhom: "", isPro: false)
        let joke = store.jokes[0]
        XCTAssertEqual(joke.timesRevealed, 0)
        store.recordReveal(joke.id)
        store.recordReveal(joke.id)
        XCTAssertEqual(store.joke(joke.id)!.timesRevealed, 2)
    }

    @MainActor
    func testUpdateJokeChangesFields() {
        let store = freshStore()
        store.addJoke(title: "Old", story: "Old story", withWhom: "", isPro: false)
        let joke = store.jokes[0]
        store.updateJoke(joke.id, title: "New", story: "New story", withWhom: "Sam")
        let updated = store.joke(joke.id)!
        XCTAssertEqual(updated.title, "New")
        XCTAssertEqual(updated.story, "New story")
        XCTAssertEqual(updated.withWhom, "Sam")
    }

    @MainActor
    func testDeleteJokeRemovesIt() {
        let store = freshStore()
        store.addJoke(title: "Removable", story: "Story", withWhom: "", isPro: false)
        let joke = store.jokes[0]
        store.deleteJoke(joke.id)
        XCTAssertTrue(store.jokes.isEmpty)
    }

    @MainActor
    func testDeleteAllDataReseedsDefaults() {
        let store = freshStore()
        store.addJoke(title: "Custom", story: "Custom story", withWhom: "", isPro: false)
        store.deleteAllData()
        XCTAssertFalse(store.jokes.isEmpty)
        XCTAssertFalse(store.jokes.contains { $0.title == "Custom" })
    }
}
