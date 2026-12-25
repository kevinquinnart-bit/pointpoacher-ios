// Point Poacher iPhone app v1.1.0 - AlertsUITests.swift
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

    func testAlertsShow() {
        continueAfterFailure = true
        let app = XCUIApplication()
        app.launchArguments = ["-ppAlertsDemo"]
        app.launch()
        let allow = home.buttons["Allow"]
        XCTAssertTrue(allow.waitForExistence(timeout: 60), "the iPhone never asked about notifications")
        keep("alerts-1-question")
        allow.tap()
        XCUIDevice.shared.press(.home)
        let banner = home.otherElements.descendants(matching: .any).matching(identifier: "NotificationShortLookView").firstMatch
        XCTAssertTrue(banner.waitForExistence(timeout: 60), "no alert came")
        keep("alerts-2-banner")
        banner.swipeDown()
        sleep(3)
        keep("alerts-3-opened")
    }
}
