// On the probe branch only: the tiny app's plain alert, then ours, on the same simulated iPhone.
import XCTest
final class MiniUITests: XCTestCase {
    private let home = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    private func keep(_ name: String) { let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); a.name = name; a.lifetime = .keepAlways; add(a) }
    func testMini() {
        continueAfterFailure = true
        for n in 1...3 {
            let app = XCUIApplication(bundleIdentifier: "com.pointpoacher.mini")
            app.launch()
            let allow = home.buttons["Allow"]
            if allow.waitForExistence(timeout: n == 1 ? 600 : 10) { allow.tap() }
            sleep(6)
            XCUIDevice.shared.press(.home)
            let b = home.otherElements.descendants(matching: .any).matching(identifier: "NotificationShortLookView").firstMatch
            let seen = b.waitForExistence(timeout: 100)
            keep("mini-\(n)-" + (seen ? "seen" : "not-seen"))
            app.activate(); sleep(25); keep("mini-\(n)-words")
            XCTAssertTrue(seen, "round \(n): no plain alert")
        }
    }
}
