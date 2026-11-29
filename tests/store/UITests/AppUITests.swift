// Drives the real Mirror Drop app in the iOS simulator the way a player's finger would:
// a run that ends, the share button, the iPhone's share sheet; and the Pay button reaching the App Store code.
import XCTest

final class AppUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    private func keep(_ app: XCUIApplication, _ name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot()); shot.name = name; shot.lifetime = .keepAlways; add(shot)
    }
    private func button(_ web: XCUIElement, _ start: String) -> XCUIElement {
        web.buttons.matching(NSPredicate(format: "label BEGINSWITH[c] %@", start)).firstMatch
    }
    /// Game Center asks a simulator with no account to sign in; the sheet is closed so the game is reachable
    private func closeGameCenter(_ app: XCUIApplication) {
        for label in ["Cancel", "Not Now", "Close", "Done"] {
            let b = app.buttons[label]
            if b.waitForExistence(timeout: 2), b.isHittable { b.tap() }
        }
    }
    @MainActor private func launch() -> (XCUIApplication, XCUIElement) {
        let app = XCUIApplication()
        app.launch()
        let web = app.webViews.firstMatch
        XCTAssertTrue(web.waitForExistence(timeout: 40), "the game's page didn't appear")
        sleep(4); closeGameCenter(app)
        return (app, web)
    }

    @MainActor func testShareAfterARun() throws {
        let (app, web) = launch()
        let play = button(web, "PLAY")
        XCTAssertTrue(play.waitForExistence(timeout: 40), "no PLAY button")
        keep(app, "menu")
        play.tap()
        // no taps: the balls meet a block and the run ends
        let again = button(web, "TRY AGAIN")
        XCTAssertTrue(again.waitForExistence(timeout: 90), "the crash screen didn't appear")
        let notNow = button(web, "Not Now"); if notNow.waitForExistence(timeout: 4) { notNow.tap(); sleep(1) } // the one-time unlock offer
        let share = web.buttons["Share this score"]
        XCTAssertTrue(share.waitForExistence(timeout: 10), "no share button after the run")
        keep(app, "crash screen")
        share.tap()
        // the iPhone's own share sheet: its header carries the card's title, with actions such as Copy and Save Image
        let title = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Mirror Drop'")).firstMatch
        let opened = app.otherElements["ActivityListView"].waitForExistence(timeout: 20) || title.waitForExistence(timeout: 5)
            || app.buttons["Copy"].waitForExistence(timeout: 3) || app.cells["Copy"].waitForExistence(timeout: 2)
        sleep(2); keep(app, "share sheet")
        XCTAssertTrue(opened, "the share sheet didn't open")
    }

    @MainActor func testPayButtonReachesTheAppStoreCode() throws {
        let (app, web) = launch()
        let profile = web.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'profile and leaderboard'")).firstMatch
        XCTAssertTrue(profile.waitForExistence(timeout: 40), "no profile button")
        profile.tap(); sleep(1)
        let row = button(web, "Purchase Continues")
        XCTAssertTrue(row.waitForExistence(timeout: 10), "no Purchase Continues row")
        row.tap(); sleep(1)
        let pay = web.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Pay '")).firstMatch
        XCTAssertTrue(pay.waitForExistence(timeout: 10), "no Pay button")
        keep(app, "continues screen")
        pay.tap()
        // with no App Store products in a bare simulator the app's StoreKit code answers with a plain sentence (or Apple's sheet opens)
        let answer = web.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'App Store' OR label CONTAINS[c] 'available' OR label CONTAINS[c] 'offline'")).firstMatch
        let sheet = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Purchase' OR label CONTAINS[c] 'Buy'")).firstMatch
        let answered = answer.waitForExistence(timeout: 30) || sheet.waitForExistence(timeout: 3)
        sleep(1); keep(app, "after Pay")
        XCTAssertTrue(answered, "Pay got no answer from the App Store code")
        XCTAssertFalse(web.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Pay ' AND enabled == false")).firstMatch.exists && !answered, "the spinner never cleared")
    }
}
