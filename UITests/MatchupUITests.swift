import XCTest

final class MatchupUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testHomeQuickPlayRecordsAWin() {
        let app = XCUIApplication()
        app.launch()
        let quickPlay = app.buttons["Quick play"]
        XCTAssertTrue(quickPlay.waitForExistence(timeout: 10))
        quickPlay.tap()

        for coordinate in ["0-0", "1-0", "0-1", "1-1", "0-2"] {
            let cell = app.buttons["grid-\(coordinate)"]
            XCTAssertTrue(cell.waitForExistence(timeout: 5))
            cell.tap()
        }

        XCTAssertTrue(app.staticTexts["Player 1 wins!"].waitForExistence(timeout: 5))
        app.buttons["Return to library"].tap()
        let scoreboard = app.buttons["Scores"]
        XCTAssertTrue(scoreboard.waitForExistence(timeout: 5))
        scoreboard.tap()
        XCTAssertTrue(app.staticTexts["Player 1 won"].waitForExistence(timeout: 5))
    }

    func testSearchOpensChessAndStartsMatch() {
        let app = XCUIApplication()
        app.launch()
        let library = app.buttons["Library"]
        XCTAssertTrue(library.waitForExistence(timeout: 10))
        library.tap()
        let search = app.textFields["Search games"]
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("Chess")
        let game = app.buttons["game-Chess"]
        XCTAssertTrue(game.waitForExistence(timeout: 5))
        game.tap()
        let start = app.buttons["Start Game"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        start.tap()
        XCTAssertTrue(app.navigationBars["Chess"].waitForExistence(timeout: 5))
        let square = app.descendants(matching: .any)["chess-0-4"].firstMatch
        XCTAssertTrue(square.waitForExistence(timeout: 10))
    }
}
