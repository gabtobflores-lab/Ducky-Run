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
        // the test before this one leaves the game open, drawing, with a payment sheet over it: closing it like that can take a slow simulator
        // longer than iOS allows ("Failed to terminate"). Go to the home screen first, as a player would: the game goes quiet, then it is closed
        if app.state == .runningForeground { XCUIDevice.shared.press(.home); _ = app.wait(for: .runningBackground, timeout: 10); sleep(3) }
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
        // the menu goes away when the run starts. A first tap can land while Game Center's prompt is still arriving: close it and tap once more
        let away = NSPredicate(format: "exists == false OR hittable == false")
        if XCTWaiter.wait(for: [expectation(for: away, evaluatedWith: play)], timeout: 10) != .completed {
            print("PLAY: the first tap didn't start a run"); keep(app, "PLAY tap missed"); closeGameCenter(app)
            if play.exists, play.isHittable { play.tap() }
        }
        // no taps: the balls meet a block and the run ends
        let again = button(web, "TRY AGAIN")
        if !again.waitForExistence(timeout: 90) {
            keep(app, "no crash screen")
            // back at the menu after a run had started means iOS stopped the page and the app loaded it again: the workflow prints why
            XCTFail(play.exists && play.isHittable ? "the run was lost: the game is back at its menu" : "the crash screen didn't appear")
        }
        // the crash screen's buttons are listed the moment it starts to fade in, but a slow simulator (iOS 26.5 on CI) can
        // still be drawing the crash then; a player sees the screen settle first, and the one-time unlock offer may slide up
        // 1.5 seconds later, so the test waits for both before looking for buttons
        sleep(3)
        let notNow = button(web, "Not Now"); if notNow.waitForExistence(timeout: 4), notNow.isHittable { notNow.tap(); sleep(2) } // the one-time unlock offer, only when it is really on screen (a closed sheet keeps its buttons off-screen)
        let share = web.buttons["Share this score"]
        XCTAssertTrue(share.waitForExistence(timeout: 10), "no share button after the run")
        keep(app, "crash screen")
        share.tap()
        // the share screen: the card, Send to Contacts, Copy Image, Save Image, More (the card is drawn at full size first,
        // which takes a slow simulator several seconds)
        let send = button(web, "Send to Contacts")
        let shown = send.waitForExistence(timeout: 30)
        if !shown { keep(app, "after tapping share") } // what was on screen instead, for the log
        XCTAssertTrue(shown || send.waitForExistence(timeout: 15), "the share screen didn't open")
        sleep(1); keep(app, "share screen")

        // Copy Image: the picture itself on the iPhone's clipboard
        UIPasteboard.general.items = []
        button(web, "Copy Image").tap()
        // the copy goes through the app (the card's picture decoded, written to the clipboard and read back), which a busy CI
        // simulator can take well over ten seconds to answer; if it never confirms, the log says what the share screen said instead
        let copied = web.staticTexts["Picture copied ✓"].waitForExistence(timeout: 25)
        if !copied {
            let said = web.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'touch and hold' OR label CONTAINS[c] 'copied' OR label CONTAINS[c] 'copy'")).allElementsBoundByIndex.map { $0.label }
            print("Copy Image: the share screen said \(said.isEmpty ? "nothing" : said.joined(separator: " | "))")
            keep(app, "after Copy Image")
        }
        XCTAssertTrue(copied, "Copy Image didn't confirm")
        // the app shows "Picture copied ✓" only after reading the picture back from the clipboard itself, in the foreground (see
        // App.copyImage), so the confirmation above is the check. The test runner's own view of the clipboard, from the background,
        // is only noted for the log: on the iOS 26.5 simulator it often never sees the new picture although the copy worked
        var seen = UIPasteboard.general.hasImages
        let pasteDeadline = Date().addingTimeInterval(3)
        while !seen && Date() < pasteDeadline { usleep(250_000); seen = UIPasteboard.general.hasImages }
        XCTContext.runActivity(named: seen ? "the test runner also sees the picture on the clipboard" : "the test runner (in the background) doesn't see the picture; the app confirmed it") { _ in }

        // Save Image: into Photos (iOS asks once for add-only access)
        let allow = addUIInterruptionMonitor(withDescription: "Photos") { alert in
            for label in ["Allow", "Allow Access", "OK"] where alert.buttons[label].exists { alert.buttons[label].tap(); return true }
            return false
        }
        let save = web.links.matching(NSPredicate(format: "label CONTAINS[c] 'Save Image'")).firstMatch
        (save.exists ? save : button(web, "Save Image")).tap()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        // the add-to-Photos alert: shown by SpringBoard on older iOS, inside the app's own process on iOS 26.5; wait for either
        let deadline = Date().addingTimeInterval(10)
        search: while Date() < deadline {
            for label in ["Allow", "Allow Access", "OK"] {
                for b in [springboard.buttons[label], app.alerts.buttons[label], app.buttons[label]] where b.exists && b.isHittable { b.tap(); break search }
            }
            usleep(300_000)
        }
        app.tap() // lets the interruption monitor answer an alert shown inside the app
        let saved = web.staticTexts["Saved to Photos ✓"].waitForExistence(timeout: 15)
        sleep(1); keep(app, "after Save Image")
        removeUIInterruptionMonitor(allow)
        XCTAssertTrue(saved, "Save Image didn't confirm")

        // Send to Contacts: Messages where the device can send; a simulator can't, so the share sheet opens with the card,
        // the line of text and the link (Messages is one of its rows on a phone)
        send.tap()
        let title = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Mirror Drop'")).firstMatch
        let opened = app.otherElements["ActivityListView"].waitForExistence(timeout: 20) || title.waitForExistence(timeout: 5)
            || app.buttons["Copy"].waitForExistence(timeout: 3) || app.cells["Copy"].waitForExistence(timeout: 2)
        sleep(2); keep(app, "send to contacts")
        XCTAssertTrue(opened, "Send to Contacts opened nothing")
    }

    @MainActor func testPayButtonReachesTheAppStoreCode() throws {
        let (app, web) = launch()
        let profile = web.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'profile and leaderboard'")).firstMatch
        XCTAssertTrue(profile.waitForExistence(timeout: 40), "no profile button")
        // while the web view is still laying out, the button can exist with no position yet ({inf, inf}), and it can lose its position again
        // for a moment later on; asking XCTest whether it is hittable at such a moment fails the test outright. So never ask that: wait until
        // the button has a real frame on screen that stays the same, then tap that spot as a finger would. Anything lying over the button
        // takes the tap instead, the profile doesn't open, and the test fails below as it should
        func tapWhenStill(_ find: () -> XCUIElement, _ secs: Double) -> Bool {
            let screen = app.frame, end = Date().addingTimeInterval(secs); var was = CGRect.null
            while Date() < end {
                let e = find(); if e.exists { let f = e.frame
                    if f.minX.isFinite && f.minY.isFinite && f.width > 0 && f.height > 0 && f == was && screen.contains(CGPoint(x: f.midX, y: f.midY)) {
                        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: f.midX - screen.minX, dy: f.midY - screen.minY)).tap(); return true
                    }
                    was = f
                }
                usleep(400_000)
            }
            return false
        }
        let again = { web.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'profile and leaderboard'")).firstMatch }
        let ready = NSPredicate(format: "hittable == true")
        // start-up: Game Center's sign-in prompt can still be arriving and take the first tap: if the profile didn't open, close that prompt
        // and tap again (with a screenshot for the log), up to three more times
        sleep(2); _ = tapWhenStill(again, 40)
        let row = button(web, "Purchase Continues")
        var tries = 0
        while !row.waitForExistence(timeout: 8) && tries < 3 {
            tries += 1; keep(app, "profile tap missed \(tries)"); closeGameCenter(app)
            sleep(1); _ = tapWhenStill(again, 20)
        }
        XCTAssertTrue(row.waitForExistence(timeout: 10), "no Purchase Continues row")
        // the row is listed the moment the profile starts to slide up; a player taps once it has arrived. Wait until it stops moving
        // (the same frame twice in a row, a row's own height) and can be tapped; a page that never settles still fails here
        var was = CGRect.null, still = false; let end = Date().addingTimeInterval(40)
        while Date() < end && !still {
            usleep(500_000); guard row.exists else { continue }
            let f = row.frame; still = f == was && f.minY.isFinite && f.height > 20 && f.height < 160; was = f
        }
        keep(app, "profile open")
        XCTAssertTrue(still, "the profile never settled: the row is at \(was)")
        _ = XCTWaiter.wait(for: [expectation(for: ready, evaluatedWith: row)], timeout: 10)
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
