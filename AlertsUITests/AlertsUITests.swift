// Point Poacher iPhone app v1.1.5 - AlertsUITests.swift
// Shows real alerts on a simulated iPhone, as a person sees them, and takes their pictures: the question the iPhone asks, the
// banner on the Home Screen, and the card once an alert is opened.
import XCTest

final class AlertsUITests: XCTestCase {
    private let home = XCUIApplication(bundleIdentifier: "com.apple.springboard")

    private func keep(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }

    private var banner: XCUIElement {
        home.otherElements.descendants(matching: .any).matching(identifier: "NotificationShortLookView").firstMatch
    }

    /// When no alert was seen: what the phone has in its list of alerts, and what it calls the things on its screen.
    private func pullDown() {
        home.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.005)).press(forDuration: 0.1, thenDragTo: home.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.8)))
        sleep(3)
    }

    private func look(_ name: String) {
        pullDown()
        keep(name)
        let t = XCTAttachment(string: home.debugDescription)
        t.name = name + "-words"; t.lifetime = .keepAlways
        add(t)
        XCUIDevice.shared.press(.home)
    }

    /// Set once an alert has been seen. No use tapping alerts on a phone that shows none: see the note below.
    private static var works = false

    func testAlertsShow() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-ppAlertsDemo"]
        app.launch()
        let allow = home.buttons["Allow"]
        // An app put on a simulated iPhone before that iPhone's alert service is up (minutes after it starts, on iOS 27) is never known to
        // the service: the question comes minutes late, and after a yes every alert is refused, however long one waits ("Source is not
        // authorized", "local client does not exist": the phone's own log, 2 Jan 2027, with a tiny app that did nothing but ask). Put on again
        // later, it works at once. So the workflow takes the app off and tries again, up to five times. A real iPhone is long past this.
        XCTAssertTrue(allow.waitForExistence(timeout: 600), "the iPhone never asked about notifications")
        keep("alerts-1-question")
        allow.tap()
        let banner = self.banner
        XCUIDevice.shared.press(.home)
        if !banner.waitForExistence(timeout: 75) { look("alerts-none"); XCTFail("no alert came"); return }
        AlertsUITests.works = true
        keep("alerts-2-banner")
        banner.swipeDown()
        sleep(3)
        keep("alerts-3-opened")
    }

    /// v1.1.4: a tap on an alert opens what the alert is about: with the app closed, with the app put away, and a page outside the app.
    /// What the app's own page then shows is checked by the app itself (SelfTest.went) and read by .github/check_selftest.py.
    func testTapOpens() throws {
        try XCTSkipUnless(AlertsUITests.works, "no alerts on this phone yet")
        continueAfterFailure = true
        tap("go|lu:1:2", closed: true, "alerts-4-tap-closed")
        tap("go|lu:7:11", closed: false, "alerts-5-tap-away")
        tap("url|https://www.premierleague.com/", closed: true, nil)
        let safari = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
        XCTAssertTrue(safari.wait(for: .runningForeground, timeout: 60), "the page outside the app never opened")
        sleep(5)
        keep("alerts-6-tap-outside")
    }

    private func tap(_ what: String, closed: Bool, _ picture: String?) {
        let app = XCUIApplication()
        app.launchArguments = ["-ppAlertsDemo"]
        app.launchEnvironment = ["PP_DEMO_TAP": what]
        app.launch()
        let allow = home.buttons["Allow"]
        if allow.waitForExistence(timeout: 12) { allow.tap() }
        sleep(4)   // the alert is set by now, to come in fifteen seconds
        XCUIDevice.shared.press(.home)
        if closed { app.terminate() }
        // An alert stays on the screen for five seconds and a slow Mac's finger can come later than that. In the phone's list of alerts it
        // stays put, so that is where it is pressed.
        _ = banner.waitForExistence(timeout: 90)
        sleep(8)
        pullDown()
        let ours = home.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'TAP TEST'")).firstMatch
        if !ours.waitForExistence(timeout: 20) { XCTFail(what + ": no alert came"); look("alerts-none-" + (closed ? "closed" : "away")); return }
        ours.tap()
        guard let p = picture else { return }
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 60), what + ": the tap did not open the app")
        sleep(75)
        keep(p)
    }
}
