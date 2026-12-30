import XCTest

@MainActor
final class CplayUITests: XCTestCase {
    private let wait: TimeInterval = 10

    override func setUp() async throws {
        continueAfterFailure = false
    }

    private func launch(reset: Bool = true, lessons: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        if reset { app.launchArguments.append("-resetProgress") }
        if !lessons { app.launchArguments.append("-skipLessons") }
        app.launch()
        return app
    }

    private func tap(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: wait), "\(element) did not appear", file: file, line: line)
        element.tap()
    }

    func testFirstBoardCanBeSolvedAndLeadsToTheNext() {
        let app = launch()
        XCTAssertTrue(app.buttons["play"].waitForExistence(timeout: wait))
        tap(app.buttons["play"])
        XCTAssertTrue(app.buttons["board-1"].waitForExistence(timeout: wait))
        XCTAssertFalse(app.buttons["board-2"].isEnabled)
        tap(app.buttons["board-1"])
        let right = app.buttons["roll-right"]
        XCTAssertTrue(right.waitForExistence(timeout: wait))
        for _ in 0 ..< 3 { right.tap() }
        XCTAssertTrue(app.staticTexts["result-title"].waitForExistence(timeout: wait))
        XCTAssertEqual(app.staticTexts["result-title"].label, "Fired to perfection")
        tap(app.buttons["next-board"])
        XCTAssertTrue(app.staticTexts["Board 2"].waitForExistence(timeout: wait))
    }

    func testRefusedMoveUndoAndPause() {
        let app = launch()
        tap(app.buttons["play"])
        tap(app.buttons["board-1"])
        XCTAssertTrue(app.buttons["roll-up"].waitForExistence(timeout: wait))
        tap(app.buttons["roll-up"])
        XCTAssertEqual(app.staticTexts["moves"].label, "Moves 0")
        XCTAssertFalse(app.buttons["undo"].isEnabled)
        tap(app.buttons["roll-right"])
        XCTAssertEqual(app.staticTexts["moves"].label, "Moves 1")
        tap(app.buttons["undo"])
        XCTAssertEqual(app.staticTexts["moves"].label, "Moves 0")
        tap(app.buttons["pause"])
        XCTAssertTrue(app.buttons["Leave the board"].waitForExistence(timeout: wait))
        tap(app.buttons["Leave the board"])
        XCTAssertTrue(app.buttons["board-1"].waitForExistence(timeout: wait))
    }

    func testStarsAndSettingsSurviveARelaunch() {
        let app = launch()
        tap(app.buttons["play"])
        tap(app.buttons["board-1"])
        let right = app.buttons["roll-right"]
        XCTAssertTrue(right.waitForExistence(timeout: wait))
        for _ in 0 ..< 3 { right.tap() }
        XCTAssertTrue(app.buttons["to-shelf"].waitForExistence(timeout: wait))
        tap(app.buttons["to-shelf"])
        XCTAssertTrue(app.buttons["board-2"].waitForExistence(timeout: wait))
        XCTAssertTrue(app.buttons["board-2"].isEnabled)
        tap(app.buttons["back"])
        tap(app.buttons["settings"])
        let sound = app.switches["sound"]
        XCTAssertTrue(sound.waitForExistence(timeout: wait))
        XCTAssertEqual(sound.value as? String, "1")
        sound.switches.firstMatch.tap()
        XCTAssertEqual(sound.value as? String, "0")
        app.terminate()

        let again = launch(reset: false)
        tap(again.buttons["play"])
        XCTAssertTrue(again.buttons["board-2"].waitForExistence(timeout: wait))
        XCTAssertTrue(again.buttons["board-2"].isEnabled)
        tap(again.buttons["back"])
        tap(again.buttons["settings"])
        XCTAssertTrue(again.switches["sound"].waitForExistence(timeout: wait))
        XCTAssertEqual(again.switches["sound"].value as? String, "0")
    }

    func testFirstBoardOpensWithAnInteractiveLesson() {
        let app = launch(lessons: true)
        tap(app.buttons["play"])
        tap(app.buttons["board-1"])
        XCTAssertTrue(app.staticTexts["The letter and the kiln"].waitForExistence(timeout: wait))
        tap(app.buttons["lesson-roll-up"])
        XCTAssertFalse(app.buttons["lesson-done"].exists)
        tap(app.buttons["lesson-roll-right"])
        tap(app.buttons["lesson-roll-right"])
        tap(app.buttons["lesson-done"])
        tap(app.buttons["roll-right"])
        XCTAssertEqual(app.staticTexts["moves"].label, "Moves 1")
        tap(app.buttons["pause"])
        tap(app.buttons["Leave the board"])
        tap(app.buttons["board-1"])
        XCTAssertTrue(app.buttons["roll-right"].waitForExistence(timeout: wait))
        XCTAssertFalse(app.staticTexts["The letter and the kiln"].exists)
    }

    func testGlazesAndDailyBoardOpen() {
        let app = launch()
        XCTAssertTrue(app.staticTexts["How to play"].waitForExistence(timeout: wait))
        tap(app.buttons["next-tip"])
        tap(app.buttons["glazes"])
        XCTAssertTrue(app.buttons["glaze-0"].waitForExistence(timeout: wait))
        XCTAssertFalse(app.buttons["glaze-1"].isEnabled)
        tap(app.buttons["back"])
        tap(app.buttons["daily"])
        XCTAssertTrue(app.buttons["roll-right"].waitForExistence(timeout: wait * 3))
        XCTAssertTrue(app.staticTexts["Daily board"].exists)
    }
}
