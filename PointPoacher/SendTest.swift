// Point Poacher iPhone app v1.1.2 - SendTest.swift
// TEST BUILDS ONLY (#if DEBUG): nothing in this file is in the app people get.
// The app as the send test drives it (AlertsUITests/SendUITests.swift, SendTests/). It opens signed in to nobody's account
// with a made-up sign-in, puts the pretend FPL and the steps in the page before the page starts, and passes what the page
// asks for to the finger: where to press, when to go to the Home Screen, when to close the app. Pictures and results are
// saved by the app itself, in Documents/sendtest.
#if DEBUG
import UIKit
import UIKit.UIGestureRecognizerSubclass
import WebKit

/// Sees every touch the phone gives the app and takes none of them, so a press the page never felt can be told from one that never came.
private final class TouchWatcher: UIGestureRecognizer {
    override init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
        cancelsTouchesInView = false; delaysTouchesBegan = false; delaysTouchesEnded = false
    }
    override func touchesBegan(_ t: Set<UITouch>, with e: UIEvent) { if let p = t.first?.location(in: nil) { SendTest.felt("down", p) } }
    override func touchesEnded(_ t: Set<UITouch>, with e: UIEvent) { if let p = t.first?.location(in: nil) { SendTest.felt("up", p) }; state = .failed }
    override func touchesCancelled(_ t: Set<UITouch>, with e: UIEvent) { if let p = t.first?.location(in: nil) { SendTest.felt("cancelled", p) }; state = .failed }
    override func canPrevent(_ g: UIGestureRecognizer) -> Bool { false }
    override func canBePrevented(by g: UIGestureRecognizer) -> Bool { false }
}

enum SendTest {
    private static var touches: [String] = []
    private static var watching = false
    private static weak var page: WKWebView?
    static func felt(_ what: String, _ p: CGPoint) {
        let f = DateFormatter(); f.dateFormat = "HH:mm:ss.SSS"
        touches.append("\(f.string(from: Date())) \(what) \(Int(p.x)),\(Int(p.y))")
        if touches.count > 12 { touches.removeFirst(touches.count - 12) }
        if what != "down" { page?.evaluateJavaScript("window.__ppPhoneFelt=(window.__ppPhoneFelt||0)+1", completionHandler: nil) }
    }
    private static let env = ProcessInfo.processInfo.environment
    static let js = env["PP_SENDTEST_JS"] ?? ""
    static var on: Bool { !js.isEmpty }
    private static let launch = env["PP_SENDTEST_LAUNCH"] ?? "1"
    private static let team = 99000001
    private static let mail = "test@example.com"
    private static var label: UILabel?
    private static let dir: URL = {
        let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("sendtest")
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        return d
    }()

    /// Shaped like a sign-in and belongs to nobody: if it ever reached FPL, FPL would refuse it.
    private static var bearer: String {
        let body = Data("{\"sub\":\"made-up\",\"exp\":4102444800,\"iat\":1797000000}".utf8)
        return String(repeating: "a", count: 40) + "." + Auth.b64url(body) + "." + String(repeating: "c", count: 40)
    }

    /// Before the page opens. The second opening changes nothing: what the app kept for itself is part of what is tested.
    static func begin(_ vc: AppViewController) {
        if launch == "1" {
            try? FileManager.default.removeItem(at: dir)
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let st = Store.shared
            st.set("saved_email", mail); st.set("bearer_token", bearer); st.set("team_id", team)
            st.set("bearer_token_" + mail, bearer); st.set("team_id_" + mail, team)
        }
        page = vc.webView
        vc.webView.accessibilityElementsHidden = true   // the finger goes by place, and reading this whole page takes a minute
        let l = UILabel(frame: CGRect(x: 0, y: 0, width: 4, height: 4))
        l.text = " "; l.isUserInteractionEnabled = false; l.isAccessibilityElement = true
        l.accessibilityIdentifier = "ppSendTest"; l.accessibilityLabel = "0|wait"
        vc.view.addSubview(l); label = l
    }

    /// Put in the page ahead of its own code.
    /// A mistake in the test itself is said out loud, or it would only look like a page that never asks for anything.
    static var pageScript: String {
        "window.__ppLaunch=\(launch);\ntry {\n" + js + "\n} catch (e) { window.webkit.messageHandlers.pp.postMessage({ m: 'sendTest', a: ['1|stuck|the test itself: ' + e] }); }"
    }

    static func say(_ text: String, _ vc: AppViewController) {
        let p = text.components(separatedBy: "|")
        guard p.count > 1 else { return }
        if !watching, let w = vc.view.window { watching = true; w.addGestureRecognizer(TouchWatcher(target: nil, action: nil)) }
        switch p[1] {
        case "missed":
            note("   " + p.dropFirst(2).joined(separator: " ") + " | the phone's own last touches: " + touches.suffix(6).joined(separator: ", "))
        case "shot":
            if p.count > 2 { snap(p[2], vc) }
        case "res", "note":
            note((p[1] == "note" ? "   " : "") + p.dropFirst(2).joined(separator: " "))
        case "tap":
            guard p.count > 3, let x = Double(p[2]), let y = Double(p[3]) else { return }
            let at = vc.webView.convert(CGPoint(x: x, y: y), to: nil)
            note("   press " + p.dropFirst(4).joined(separator: " ") + " at \(Int(at.x)),\(Int(at.y))")
            tell("\(p[0])|tap|\(at.x)|\(at.y)")
        case "done":
            try? p.dropFirst(2).joined(separator: "|").write(to: dir.appendingPathComponent("done.json"), atomically: true, encoding: .utf8)
            tell("\(p[0])|done")
        default:
            note("   " + p.dropFirst().joined(separator: " "))
            tell(text)
        }
    }

    private static func tell(_ s: String) {
        label?.accessibilityLabel = s
        if let l = label { l.superview?.bringSubviewToFront(l) }
    }

    private static func note(_ s: String) {
        let f = DateFormatter(); f.dateFormat = "HH:mm:ss"
        let u = dir.appendingPathComponent("log.txt"), line = f.string(from: Date()) + " " + s + "\n"
        if let h = try? FileHandle(forWritingTo: u) { h.seekToEndOfFile(); h.write(Data(line.utf8)); h.closeFile() }
        else { try? line.write(to: u, atomically: true, encoding: .utf8) }
    }

    private static func snap(_ name: String, _ vc: AppViewController) {
        guard let w = vc.view.window else { return }
        let f = UIGraphicsImageRendererFormat.default(); f.scale = 2
        let img = UIGraphicsImageRenderer(bounds: w.bounds, format: f).image { _ in _ = w.drawHierarchy(in: w.bounds, afterScreenUpdates: true) }
        try? img.pngData()?.write(to: dir.appendingPathComponent(name.filter { $0.isLetter || $0.isNumber || $0 == "-" } + ".png"))
    }
}
#endif
