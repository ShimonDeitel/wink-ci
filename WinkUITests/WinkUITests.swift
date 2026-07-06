import XCTest

final class WinkUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func launchApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTestReset"]
        app.launch()
        return app
    }

    func testAddJokeFromMainList() throws {
        let app = launchApp()

        let addButton = app.buttons["addJokeButton"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        let titleField = app.textFields["jokeTitleField"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 5), "Add Joke sheet did not appear")
        titleField.tap()
        titleField.typeText("The elevator standoff")

        let storyField = app.textViews.matching(identifier: "jokeStoryField").firstMatch
        let storyFieldAsTextField = app.textFields["jokeStoryField"]
        if storyField.waitForExistence(timeout: 2) {
            storyField.tap()
            storyField.typeText("We both held the door for way too long.")
        } else if storyFieldAsTextField.waitForExistence(timeout: 2) {
            storyFieldAsTextField.tap()
            storyFieldAsTextField.typeText("We both held the door for way too long.")
        }

        let saveButton = app.buttons["jokeSaveButton"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5))
        saveButton.tap()

        XCTAssertTrue(app.staticTexts["The elevator standoff"].waitForExistence(timeout: 5), "New joke did not appear on the list")
    }

    func testAddJokeFromSettings() throws {
        let app = launchApp()
        app.tabBars.buttons["Settings"].tap()

        app.buttons["settingsAddJokeButton"].tap()
        let titleField = app.textFields["jokeTitleField"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 5))
        titleField.tap()
        titleField.typeText("Backup Joke")

        let storyField = app.textViews.matching(identifier: "jokeStoryField").firstMatch
        let storyFieldAsTextField = app.textFields["jokeStoryField"]
        if storyField.waitForExistence(timeout: 2) {
            storyField.tap()
            storyField.typeText("A backup story.")
        } else if storyFieldAsTextField.waitForExistence(timeout: 2) {
            storyFieldAsTextField.tap()
            storyFieldAsTextField.typeText("A backup story.")
        }
        app.buttons["jokeSaveButton"].tap()

        XCTAssertTrue(app.staticTexts["Backup Joke"].waitForExistence(timeout: 5))
    }

    func testHoldToUnlockRevealsStory() throws {
        let app = launchApp()

        let lockedCard = app.descendants(matching: .any)["lockedJoke_The parking garage incident"]
        XCTAssertTrue(lockedCard.waitForExistence(timeout: 5), "Locked joke card did not appear")
        lockedCard.press(forDuration: 0.7)

        let unlockedCard = app.descendants(matching: .any)["unlockedJoke_The parking garage incident"]
        XCTAssertTrue(unlockedCard.waitForExistence(timeout: 5), "Joke did not unlock after long-press")
        XCTAssertTrue(app.staticTexts["jokeStory_The parking garage incident"].waitForExistence(timeout: 5), "Story text did not reveal")
    }

    func testEditJokeFromSettings() throws {
        let app = launchApp()
        app.tabBars.buttons["Settings"].tap()

        let editButton = app.buttons.matching(identifier: "editJoke_The parking garage incident").firstMatch
        XCTAssertTrue(editButton.waitForExistence(timeout: 5))
        editButton.tap()

        let titleField = app.textFields["jokeTitleField"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 5))
        titleField.tap()
        let stringValue = titleField.value as? String ?? ""
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        titleField.typeText(deleteString)
        titleField.typeText("The garage saga")

        app.buttons["jokeSaveButton"].tap()

        XCTAssertTrue(app.staticTexts["The garage saga"].waitForExistence(timeout: 5), "Joke rename did not apply")
    }

    func testDeleteJokeViaSwipe() throws {
        let app = launchApp()
        app.tabBars.buttons["Settings"].tap()

        app.buttons["settingsAddJokeButton"].tap()
        let titleField = app.textFields["jokeTitleField"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 5))
        titleField.tap()
        titleField.typeText("Disposable Joke")
        let storyField = app.textViews.matching(identifier: "jokeStoryField").firstMatch
        let storyFieldAsTextField = app.textFields["jokeStoryField"]
        if storyField.waitForExistence(timeout: 2) {
            storyField.tap()
            storyField.typeText("Disposable story.")
        } else if storyFieldAsTextField.waitForExistence(timeout: 2) {
            storyFieldAsTextField.tap()
            storyFieldAsTextField.typeText("Disposable story.")
        }
        app.buttons["jokeSaveButton"].tap()
        XCTAssertTrue(app.staticTexts["Disposable Joke"].waitForExistence(timeout: 5))

        app.staticTexts["Disposable Joke"].swipeLeft()

        let deleteButton = app.buttons["deleteJokeSwipe_Disposable Joke"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 5), "Swipe-to-delete action did not appear")
        deleteButton.tap()

        XCTAssertFalse(app.staticTexts["Disposable Joke"].waitForExistence(timeout: 3), "Joke was not deleted")
    }

    func testFreeLimitTriggersPaywallAtFourthJoke() throws {
        let app = launchApp()
        // Seed data already has 2 jokes; add 1 more to hit the free cap of 3, then try a 4th.
        for title in ["Third Joke", "Fourth Joke"] {
            let addButton = app.buttons["addJokeButton"]
            addButton.tap()
            let titleField = app.textFields["jokeTitleField"]
            if titleField.waitForExistence(timeout: 3) {
                titleField.tap()
                titleField.typeText(title)
                let storyField = app.textViews.matching(identifier: "jokeStoryField").firstMatch
                let storyFieldAsTextField = app.textFields["jokeStoryField"]
                if storyField.waitForExistence(timeout: 2) {
                    storyField.tap()
                    storyField.typeText("Filler story.")
                } else if storyFieldAsTextField.waitForExistence(timeout: 2) {
                    storyFieldAsTextField.tap()
                    storyFieldAsTextField.typeText("Filler story.")
                }
                app.buttons["jokeSaveButton"].tap()
            }
        }
        XCTAssertTrue(app.staticTexts["Wink Pro"].waitForExistence(timeout: 5), "Paywall did not appear after hitting the free joke limit")
    }

    func testSimulatedPurchaseUnlocksUnlimitedJokes() throws {
        let app = launchApp()
        for title in ["Third Joke", "Fourth Joke"] {
            let addButton = app.buttons["addJokeButton"]
            addButton.tap()
            let titleField = app.textFields["jokeTitleField"]
            if titleField.waitForExistence(timeout: 3) {
                titleField.tap()
                titleField.typeText(title)
                let storyField = app.textViews.matching(identifier: "jokeStoryField").firstMatch
                let storyFieldAsTextField = app.textFields["jokeStoryField"]
                if storyField.waitForExistence(timeout: 2) {
                    storyField.tap()
                    storyField.typeText("Filler story.")
                } else if storyFieldAsTextField.waitForExistence(timeout: 2) {
                    storyFieldAsTextField.tap()
                    storyFieldAsTextField.typeText("Filler story.")
                }
                app.buttons["jokeSaveButton"].tap()
            }
        }
        XCTAssertTrue(app.staticTexts["Wink Pro"].waitForExistence(timeout: 5))

        let unlockButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Unlock'")).firstMatch
        XCTAssertTrue(unlockButton.waitForExistence(timeout: 5))
        unlockButton.tap()

        let confirmButton = app.buttons["Subscribe"].exists ? app.buttons["Subscribe"] : app.buttons["Buy"]
        if confirmButton.waitForExistence(timeout: 5) {
            confirmButton.tap()
        }

        XCTAssertTrue(app.staticTexts["Wink Pro unlocked"].waitForExistence(timeout: 10) || app.buttons["addJokeButton"].waitForExistence(timeout: 10))

        let addButton = app.buttons["addJokeButton"]
        if addButton.waitForExistence(timeout: 5) {
            var tapped = false
            for _ in 0..<16 {
                if addButton.isHittable {
                    addButton.tap()
                    tapped = true
                    break
                }
                Thread.sleep(forTimeInterval: 0.5)
            }
            if !tapped {
                addButton.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            }
            let titleField = app.textFields["jokeTitleField"]
            if titleField.waitForExistence(timeout: 5) {
                titleField.tap()
                titleField.typeText("Fifth Joke")
                let storyField = app.textViews.matching(identifier: "jokeStoryField").firstMatch
                let storyFieldAsTextField = app.textFields["jokeStoryField"]
                if storyField.waitForExistence(timeout: 2) {
                    storyField.tap()
                    storyField.typeText("Filler story.")
                } else if storyFieldAsTextField.waitForExistence(timeout: 2) {
                    storyFieldAsTextField.tap()
                    storyFieldAsTextField.typeText("Filler story.")
                }
                app.buttons["jokeSaveButton"].tap()
                XCTAssertTrue(app.staticTexts["Fifth Joke"].waitForExistence(timeout: 5))
            }
        }
    }
}
