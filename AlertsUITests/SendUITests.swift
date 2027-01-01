// Point Poacher iPhone app v1.1.2 - SendUITests.swift
// The finger for the send test: presses the simulated iPhone's screen where the page says its next button is, puts the app
// away and brings it back, closes it and opens it again. What is pressed, and whether it did what it says, is in
// SendTests/steps.js; FPL is the pretend one in SendTests/pretend-fpl.js, so nothing here touches anybody's team.
import XCTest

final class SendUITests: XCTestCase {
    func testSends() throws {
        continueAfterFailure = false
        let b = Bundle(for: SendUITests.self)
        var js = ""
        for n in ["pretend-fpl", "steps"] {
            let u = try XCTUnwrap(b.url(forResource: n, withExtension: "js") ?? b.url(forResource: n, withExtension: "js", subdirectory: "SendTests"), n + ".js is not in the test")
            js += try String(contentsOf: u, encoding: .utf8) + "\n"
        }
        let app = XCUIApplication()
        app.launchEnvironment = ["PP_SENDTEST_JS": js, "PP_SENDTEST_LAUNCH": "1"]
        app.launch()
        let says = app.staticTexts["ppSendTest"]
        XCTAssertTrue(says.waitForExistence(timeout: 90), "the app never started the test")
        var last = 0, heard = Date()
        let end = Date().addingTimeInterval(50 * 60)
        while Date() < end {
            if Date().timeIntervalSince(heard) > 300 { XCTFail("nothing asked for in five minutes, after step \(last)"); return }
            let p = (says.exists ? says.label : "").components(separatedBy: "|")
            guard p.count > 1, let n = Int(p[0]), n > last else { usleep(150_000); continue }
            last = n; heard = Date()
            switch p[1] {
            case "tap":
                guard p.count > 3, let x = Double(p[2]), let y = Double(p[3]) else { continue }
                app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: y)).tap()
            case "home":
                XCUIDevice.shared.press(.home)
                sleep(UInt32(p.count > 2 ? p[2] : "30") ?? 30)
                app.activate()
                heard = Date()
            case "stuck":
                XCTFail(p.dropFirst(2).joined(separator: " ")); return
            case "kill":
                app.terminate()
                sleep(3)
                app.launchEnvironment["PP_SENDTEST_LAUNCH"] = "2"
                app.launch()
                XCTAssertTrue(says.waitForExistence(timeout: 90), "the app did not open again")
            case "done":
                return
            default: break
            }
        }
        XCTFail("the steps never finished")
    }
}
