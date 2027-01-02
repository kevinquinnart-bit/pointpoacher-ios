// Point Poacher iPhone app v1.1.4 - AlertsUITests.swift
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

    func testAlertsShow() {
        continueAfterFailure = true
        let app = XCUIApplication()
        app.launchArguments = ["-ppAlertsDemo"]
        app.launch()
        let allow = home.buttons["Allow"]
        // A simulated iPhone that has just been started on iOS 27 needs up to fifteen minutes before its alerts work: a tiny app that did
        // nothing but ask waited three for its question, and its first alert was then refused ("Source is not authorized"), 2 Jan 2027.
        // After that they all come at once, ours too. So: a long wait for the question, and several goes at the first alert.
        XCTAssertTrue(allow.waitForExistence(timeout: 600), "the iPhone never asked about notifications")
        keep("alerts-1-question")
        allow.tap()
        let banner = self.banner
        var goes = 1
        XCUIDevice.shared.press(.home)
        while !banner.waitForExistence(timeout: 60) {
            if goes == 10 { XCTFail("no alert came"); look("alerts-none"); return }
            goes += 1
            app.launch()
            sleep(6)
            XCUIDevice.shared.press(.home)
        }
        print("alerts came at go \(goes)")
        keep("alerts-2-banner")
        banner.swipeDown()
        sleep(3)
        keep("alerts-3-opened")
    }

    /// v1.1.4: a tap on an alert opens what the alert is about: with the app closed, with the app put away, and a page outside the app.
    /// What the app's own page then shows is checked by the app itself (SelfTest.went) and read by .github/check_selftest.py.
    func testTapOpens() {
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
        let banner = self.banner
        if !banner.waitForExistence(timeout: 90) {
            // A slow Mac can take longer to close the app than the alert stays on the screen: then it is in the phone's list of alerts.
            pullDown()
            if !banner.waitForExistence(timeout: 10) { XCTFail(what + ": no alert came"); look("alerts-none-" + (closed ? "closed" : "away")); return }
        }
        banner.tap()
        guard let p = picture else { return }
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 60), what + ": the tap did not open the app")
        sleep(75)
        keep(p)
    }
}
