// Point Poacher iPhone app v1.0.4 - SelfTest.swift
// Only runs when the build machine starts the app with -ppSelfTest. It walks the first steps a new user takes and writes
// what it found to files the build machine reads back and puts in the build report:
//   stage1.json  the app page has loaded: version, bridge present, sign-in card showing, any page errors
//   stage2.json  Sign in was tapped: the Premier League page opened, with its email and password boxes
//   stage3.json  Back was tapped on that page: the app page loaded again, sign-in card showing
//   stage4.json  v1.0.4: the hand-over after a sign-in (a made-up sign-in, so FPL refuses it): the green start-up
//                screen must lift and the app page must open, not sit on green (Kevin's freeze on 1 Dec)
// v1.0.1: each stage also saves its own picture of the screen (stageN.png). The build machine's own screenshots
// stopped changing after the first one on 30 Nov, so they could not show the later stages.
import UIKit
import WebKit

enum SelfTest {
    static var appLoads = 0
    static let dir: URL = {
        let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("selftest")
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        return d
    }()

    static let errorCatcher = """
    (function(){
      window.__ppErrs = [];
      window.addEventListener('error', function(e){ try { window.__ppErrs.push(String(e.message) + ' @' + String(e.filename || '').split('/').pop() + ':' + e.lineno); } catch(_) {} });
      window.addEventListener('unhandledrejection', function(e){ try { window.__ppErrs.push('promise: ' + String(e.reason && (e.reason.message || e.reason))); } catch(_) {} });
    })();
    """

    static let pageReport = """
    (function(){
      function shown(id){ var e = document.getElementById(id); if (!e) return 'missing';
        var r = e.getBoundingClientRect(); return (getComputedStyle(e).display !== 'none' && r.width > 0 && r.height > 0) ? 'shown' : 'hidden'; }
      return JSON.stringify({
        build: String(window._ppBuild || ''),
        href: location.href,
        nativeApp: !!window.NativeApp,
        nativeAppPlatform: window.NativeApp ? String(window.NativeApp.platform || '') : '',
        appVersionSeen: window.NativeApp ? window.NativeApp.getAppVersion() : '',
        signInPanel: shown('syncSetupView'),
        signInButton: shown('loginBtn'),
        teamIdBox: shown('manualTeamIdInput'),
        signInNativeTest: typeof window._ppSignInNative === 'function' ? window._ppSignInNative() : null,
        viewport: innerWidth + 'x' + innerHeight,
        bodyChars: document.body ? document.body.innerText.length : 0,
        errors: (window.__ppErrs || []).slice(0, 25)
      });
    })();
    """

    static let plReport = """
    (function(){
      return JSON.stringify({
        host: location.host,
        title: document.title,
        emailBox: !!document.querySelector('input[type=email],input[name=username],input[name=email],input[autocomplete=username],input[autocomplete=email]'),
        passwordBox: !!document.querySelector('input[type=password]'),
        bodyChars: document.body ? document.body.innerText.length : 0
      });
    })();
    """

    static func begin(_ vc: AppViewController) {
        try? FileManager.default.removeItem(at: dir)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        write("started.json", "{\"at\":\"\(Date())\"}")
    }

    static func write(_ name: String, _ text: String) {
        try? text.write(to: dir.appendingPathComponent(name), atomically: true, encoding: .utf8)
    }

    /// A picture of the whole screen as the app draws it, saved before the stage's results so both are there together.
    static func snap(_ name: String) {
        guard let w = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) ?? UIApplication.shared.windows.first else { return }
        let img = UIGraphicsImageRenderer(bounds: w.bounds).image { _ in _ = w.drawHierarchy(in: w.bounds, afterScreenUpdates: true) }
        try? img.pngData()?.write(to: dir.appendingPathComponent(name))
    }

    static func after(_ s: Double, _ f: @escaping () -> Void) { DispatchQueue.main.asyncAfter(deadline: .now() + s, execute: f) }

    static func pageLoaded(_ vc: AppViewController) {
        appLoads += 1
        let n = appLoads
        if n > 3 { return }
        if n == 3 { return }   // stage 4 is timed from the hand-over itself, not from the page finishing (it may never finish)
        after(12) {
            vc.webView.evaluateJavaScript(pageReport) { r, e in
                snap(n == 1 ? "stage1.png" : "stage3.png")
                write(n == 1 ? "stage1.json" : "stage3.json", (r as? String) ?? "{\"error\":\"\(String(describing: e))\"}")
                if n == 1 {
                    // tap Sign in the way the page does it (the card's button calls addAccount())
                    after(6) { vc.webView.evaluateJavaScript("addAccount()", completionHandler: nil) }
                } else {
                    after(6) { handOver(vc) }
                }
            }
        }
    }

    /// v1.0.2: waits for the Premier League page the way a person would, up to 60 seconds, instead of a fixed 14.
    /// On 30 Nov one run found the page still loading at 14 seconds (blank, spinner turning) and failed the check.
    static func signInShown(_ s: SignInViewController) {
        let start = Date()
        func look() {
            guard let wv = s.webView else { write("stage2.json", "{\"error\":\"no sign-in page\"}"); return }
            wv.evaluateJavaScript(plReport) { r, e in
                let text = (r as? String) ?? "{\"error\":\"\(String(describing: e))\"}"
                let waited = Int(Date().timeIntervalSince(start))
                if !text.contains("\"passwordBox\":true") && waited < 60 { after(2) { look() }; return }
                after(3) {   // let the page settle before its picture is taken
                    snap("stage2.png")
                    write("stage2.json", text.replacingOccurrences(of: "{\"host\"", with: "{\"waitedSeconds\":\(waited),\"host\""))
                    after(6) {
                        // tap Back
                        s.dismiss(animated: true) { s.onCancel?() }
                    }
                }
            }
        }
        after(4) { look() }
    }

    /// v1.0.4: the same call a finished sign-in makes, with a made-up sign-in.
    static func handOver(_ vc: AppViewController) {
        vc.openApp(bearer: "selftest-not-a-real-sign-in")
        after(25) {
            let js = "JSON.stringify({ href: location.href, nativeApp: !!window.NativeApp, bodyChars: document.body ? document.body.innerText.length : 0 })"
            vc.webView.evaluateJavaScript(js) { r, _ in
                snap("stage4.png")
                var o: [String: Any] = [:]
                if let t = r as? String, let d = t.data(using: .utf8), let j = try? JSONSerialization.jsonObject(with: d) as? [String: Any] { o = j }
                o["coverShowing"] = vc.coverShowing
                o["steps"] = vc.steps
                if let d = try? JSONSerialization.data(withJSONObject: o), let t = String(data: d, encoding: .utf8) { write("stage4.json", t) }
                after(4) { write("done.json", "{\"ok\":true}") }
            }
        }
    }

    static func received(_ vc: AppViewController, _ body: [String: Any]) {}
}
