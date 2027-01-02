// Point Poacher iPhone app v1.1.5 - SelfTest.swift
// Only runs when the build machine starts the app with -ppSelfTest. It walks the first steps a new user takes and writes
// what it found to files the build machine reads back and puts in the build report:
//   stage1.json  the app page has loaded: version, bridge present, sign-in card showing, any page errors
//   stage2.json  Sign in was tapped: the Premier League page opened, with its email and password boxes
//   stage3.json  Back was tapped on that page: the app page loaded again, sign-in card showing
//   stage4.json  v1.0.4: the hand-over after a sign-in (a made-up sign-in, so FPL refuses it): the green start-up
//                screen must lift and the app page must open, not sit on green (Kevin's freeze on 1 Dec)
// v1.0.5: A REAL SIGN-IN (Kevin, 1 Dec: Appetize's free machine kept dropping, so "we can't see it"). When the build
//   machine passes a test account (PP_TEST_EMAIL / PP_TEST_PASSWORD, kept as hidden GitHub settings, never in the
//   project), stage 2 types it into the Premier League page and signs in, and stage 3 is the app opened signed in:
//   sign-in received, green screen lifted, the team loaded. The typed text is made invisible on screen first. Without
//   the account it runs the old Back / made-up hand-over stages. Every second the screen is also saved (frames/), and
//   the build machine turns those into a short film for the report page.
// v1.0.1: each stage also saves its own picture of the screen (stageN.png). The build machine's own screenshots
// stopped changing after the first one on 30 Nov, so they could not show the later stages.
import UIKit
import UserNotifications
import WebKit

enum SelfTest {
    static var appLoads = 0
    static weak var app: AppViewController?
    static var frameNo = 0
    static let creds: (String, String)? = {
        let e = ProcessInfo.processInfo.environment
        guard let a = e["PP_TEST_EMAIL"], let b = e["PP_TEST_PASSWORD"], !a.isEmpty, !b.isEmpty else { return nil }
        return (a, b)
    }()
    static func jsStr(_ x: String) -> String {
        guard let d = try? JSONSerialization.data(withJSONObject: [x]), let t = String(data: d, encoding: .utf8) else { return "\"\"" }
        return String(t.dropFirst().dropLast())
    }
    /// Fills the Premier League form: accepts the cookie notice, types the email and password (their text hidden), presses
    /// the sign-in button once per page. Reports only which boxes and buttons it saw, never what was typed.
    static func fillJs(_ email: String, _ pass: String) -> String {
        return """
        (function(E, P){
          /* v1.0.7: only ever on the Premier League's own sign-in page. 1.0.6 pressed "Sign in with Google" and then typed
             into Google's own sign-in page; nothing is typed or pressed anywhere else now. */
          if (location.host !== 'account.premierleague.com') return JSON.stringify({ host: location.host, path: location.pathname, did: ['not the Premier League page: left alone'] });
          function vis(el){ if (!el) return false; var r = el.getBoundingClientRect(); return r.width > 0 && r.height > 0 && getComputedStyle(el).visibility !== 'hidden'; }
          function setv(el, v){ var d = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value'); d.set.call(el, v); el.dispatchEvent(new Event('input', { bubbles: true })); el.dispatchEvent(new Event('change', { bubbles: true })); el.dispatchEvent(new Event('blur', { bubbles: true })); }
          if (!document.getElementById('__ppHide')) { var st = document.createElement('style'); st.id = '__ppHide'; st.textContent = 'input{color:transparent!important;-webkit-text-fill-color:transparent!important;caret-color:transparent!important}'; (document.head || document.documentElement).appendChild(st); }
          var did = [];
          var all = [].slice.call(document.querySelectorAll('button,input[type=submit],a[role=button]')).filter(vis);
          var acc = all.filter(function(x){ return /accept all|accept cookies|^accept$|allow all|agree/i.test((x.innerText || x.value || '').trim()); })[0];
          if (acc && !window.__ppAcc) { window.__ppAcc = 1; acc.click(); did.push('cookies accepted'); }
          var ins = [].slice.call(document.querySelectorAll('input')).filter(vis);
          var em = ins.filter(function(i){ return i.type !== 'password' && i.type !== 'hidden' && i.type !== 'checkbox' && /email|user|login/i.test([i.type, i.name, i.id, i.autocomplete, i.placeholder].join(' ')); })[0];
          var pw = ins.filter(function(i){ return i.type === 'password'; })[0];
          if (em && !em.value) { setv(em, E); did.push('email typed'); }
          if (pw && !pw.value) { setv(pw, P); did.push('password typed'); }
          /* v1.0.6: the button under the boxes, not the "Sign In" tab above them (1.0.5 pressed the tab, 1 Dec run) */
          var field = pw || em, fy = field ? field.getBoundingClientRect().top : -1;
          /* v1.0.7: the button whose whole label is "Sign In" (or Log in / Continue / Next), below the boxes. Not the first
             submit button in the form: on this page that is "Sign in with Google". */
          var cands = all.filter(function(x){ var t = (x.innerText || x.value || '').replace(/\\s+/g, ' ').trim(); return /^(sign in|log in|login|continue|next)$/i.test(t); });
          var b = cands.filter(function(x){ return x.getBoundingClientRect().top > fy; })[0] || null;
          if (b && ((em && em.value) || (pw && pw.value)) && !window.__ppClicked) { window.__ppClicked = 1; setTimeout(function(){ b.click(); }, 700); did.push('pressed: ' + (b.innerText || b.value || '').trim().slice(0, 24)); }
          return JSON.stringify({ host: location.host, path: location.pathname, did: did,
            boxes: ins.map(function(i){ return [i.type, i.name, i.id, i.autocomplete].join('/'); }).slice(0, 8),
            buttons: all.map(function(x){ return (x.innerText || x.value || '').trim().slice(0, 30); }).slice(0, 8) });
        })(\(jsStr(email)), \(jsStr(pass)))
        """
    }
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
        app = vc
        try? FileManager.default.removeItem(at: dir)
        try? FileManager.default.createDirectory(at: dir.appendingPathComponent("frames"), withIntermediateDirectories: true)
        write("started.json", "{\"at\":\"\(Date())\",\"realSignIn\":\(creds != nil)}")
        func tick() {
            if frameNo >= 320 || FileManager.default.fileExists(atPath: dir.appendingPathComponent("done.json").path) { return }
            frameNo += 1
            snap(String(format: "frames/f%04d.png", frameNo))
            after(1) { tick() }
        }
        after(1) { tick() }
        alerts()
    }

    /// Every kind of alert card drawn to a picture, and the deadline reminders set and counted. Alerts are allowed without the
    /// iPhone's question, which only a person can answer.
    static func alerts() {
        DispatchQueue.global(qos: .userInitiated).async {
            var drawn: [String] = []
            func keep(_ name: String, _ c: AlertCard?) {
                guard let c = c, let d = c.picture.pngData() else { return }
                try? d.write(to: dir.appendingPathComponent("card-\(name).png"))
                drawn.append(name)
            }
            keep("deadline", AlertSamples.deadline)
            for (name, _, json) in AlertSamples.all { keep(name, Art(json: json).flatMap(AlertCard.build)) }
            DispatchQueue.main.async {
                Alerts.shared.ask(quietly: true) { st in
                    let day = Date().timeIntervalSince1970 * 1000
                    let two = [2.0, 9.0].enumerated().map { "{\"gw\":\($0.offset + 18),\"at\":\(Int(day + $0.element * 86_400_000))}" }.joined(separator: ",")
                    Alerts.shared.setReminders("{\"on\":true,\"offsets\":[1440,180,60],\"deadlines\":[\(two)]}")
                    let start = Date()
                    func count() {
                        Alerts.shared.waitingReminders { n in
                            let took = Int(Date().timeIntervalSince(start))
                            // Each has its picture drawn first, which takes a slow Mac's simulated iPhone some seconds.
                            if n < 6 && took < 90 { after(2) { count() }; return }
                            write("alerts.json", jsonText(["cards": drawn, "wanted": AlertSamples.all.count + 1, "status": st, "reminders": n, "remindersTook": took]))
                            Alerts.shared.setReminders("{\"on\":false}")
                        }
                    }
                    after(2) { count() }
                }
            }
        }
    }

    /// Started with -ppAlertsDemo: asks the way a person is asked, then sends itself a few alerts to be seen.
    /// v1.1.4: asked once the app is on the screen, as a person's press would.
    static func demo() {
        if UIApplication.shared.applicationState != .active { after(1) { demo() }; return }
        after(3) { demoAsk() }
    }

    private static func demoAsk() {
        Alerts.shared.ask { st in
            write("tap-asked.json", jsonText(["status": st]))
            if st != "granted" { return }
            // v1.1.4: one alert that opens something, for the test of a tap: PP_DEMO_TAP is "go|lu:1:2" or "url|https://..."
            if let t = ProcessInfo.processInfo.environment["PP_DEMO_TAP"], let cut = t.firstIndex(of: "|") {
                UNUserNotificationCenter.current().removeAllDeliveredNotifications()   // a list with this one alert in it
                let n = UNMutableNotificationContent()
                n.title = "TAP TEST"; n.body = String(t[t.index(after: cut)...])
                n.userInfo = [String(t[..<cut]): n.body]
                UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "tap " + t, content: n, trigger: UNTimeIntervalNotificationTrigger(timeInterval: 15, repeats: false)))
                return
            }
            DispatchQueue.global(qos: .userInitiated).async {
                let centre = UNUserNotificationCenter.current()
                for (i, k) in ["price", "lineups", "goal"].enumerated() {
                    guard let s = AlertSamples.all.first(where: { $0.0 == k }), let n = AlertSamples.alert(s.1, s.2) else { continue }
                    centre.add(UNNotificationRequest(identifier: k, content: n, trigger: UNTimeIntervalNotificationTrigger(timeInterval: Double(12 + i * 2), repeats: false)))
                }
            }
        }
    }

    /// v1.1.4, test builds only: what a tapped alert opened in the page. Looked at until the match is up, for a minute at most.
    static func went(_ go: String, _ vc: AppViewController) {
        let start = Date(), name = "tap-" + go.filter { $0.isNumber || $0.isLetter }
        func look() {
            let js = "(function(){ var e = document.getElementById('h2hPopup'), r = e && e.getBoundingClientRect(); return JSON.stringify({ up: !!(r && r.width > 0 && r.height > 0), text: e ? e.innerText.replace(/\\s+/g, ' ').slice(0, 300) : '', build: String(window._ppBuild || '') }); })()"
            vc.webView.evaluateJavaScript(js) { r, _ in
                let t = (r as? String) ?? "{}", took = Int(Date().timeIntervalSince(start))
                if !t.contains("\"up\":true") && took < 60 { after(2) { look() }; return }
                after(4) { snap(name + ".png"); write(name + ".json", t.replacingOccurrences(of: "{\"up\"", with: "{\"seconds\":\(took),\"up\"")) }
            }
        }
        look()
    }

    static func write(_ name: String, _ text: String) {
        try? text.write(to: dir.appendingPathComponent(name), atomically: true, encoding: .utf8)
    }

    /// A picture of the whole screen as the app draws it, saved before the stage's results so both are there together.
    static func snap(_ name: String) {
        let all = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap { $0.windows }
        guard let w = all.first(where: { $0.isKeyWindow }) ?? all.first else { return }
        let img = UIGraphicsImageRenderer(bounds: w.bounds).image { _ in _ = w.drawHierarchy(in: w.bounds, afterScreenUpdates: true) }
        try? img.pngData()?.write(to: dir.appendingPathComponent(name))
    }

    static func after(_ s: Double, _ f: @escaping () -> Void) { DispatchQueue.main.asyncAfter(deadline: .now() + s, execute: f) }

    static func pageLoaded(_ vc: AppViewController) {
        appLoads += 1
        let n = appLoads
        if n == 2 && creds != nil { signedIn(vc); return }   // v1.0.5: the app has opened after the real sign-in
        if n > 3 { return }
        if n == 3 { return }   // stage 4 is timed from the hand-over itself, not from the page finishing (it may never finish)
        started(vc, Date()) {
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

    /// Waits for the page's own start-up picture to lift, up to a minute, and then for the screen under it to settle.
    static func started(_ vc: AppViewController, _ from: Date, _ then: @escaping () -> Void) {
        let js = "(function(){ var s = document.getElementById('loadingSquad'); return document.documentElement.classList.contains('pp-boot') || (!!s && getComputedStyle(s).display !== 'none'); })()"
        after(2) {
            vc.webView.evaluateJavaScript(js) { up, _ in
                if (up as? Bool) == true && Date().timeIntervalSince(from) < 60 { started(vc, from, then) } else { after(8, then) }
            }
        }
    }

    /// v1.0.2: waits for the Premier League page the way a person would, instead of a fixed 14 seconds.
    /// On 30 Nov one run found the page still loading at 14 seconds (blank, spinner turning) and failed the check; on 25 Dec an
    /// Intel Mac's simulated iPhone still had it blank at 60, and the same sign-in then went through. So it waits up to 150.
    static func signInShown(_ s: SignInViewController) {
        let start = Date()
        func look() {
            guard let wv = s.webView else { write("stage2.json", "{\"error\":\"no sign-in page\"}"); return }
            wv.evaluateJavaScript(plReport) { r, e in
                let text = (r as? String) ?? "{\"error\":\"\(String(describing: e))\"}"
                let waited = Int(Date().timeIntervalSince(start))
                if !text.contains("\"passwordBox\":true") && waited < 150 { after(2) { look() }; return }
                after(3) {   // let the page settle before its picture is taken
                    snap("stage2.png")
                    write("stage2.json", text.replacingOccurrences(of: "{\"host\"", with: "{\"waitedSeconds\":\(waited),\"autoSignIn\":\(creds != nil),\"host\""))
                    if let c = creds { after(2) { autoFill(s, c.0, c.1, Date(), []) }; return }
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

    /// v1.0.5: keeps filling and pressing until the sign-in is received, or 120 seconds pass.
    static func autoFill(_ s: SignInViewController, _ e: String, _ p: String, _ start: Date, _ log: [String]) {
        let got = app?.steps.contains(where: { $0.contains("Sign-in received") }) ?? false
        let waited = Date().timeIntervalSince(start)
        if got || waited > 120 || s.view.window == nil {
            write("fill.json", jsonText(["signInReceived": got, "seconds": Int(waited), "log": Array(log.suffix(20))]))
            if !got { write("stage3.json", jsonText(["mode": "signedin", "signedIn": false, "steps": app?.steps ?? []])); after(4) { write("done.json", "{\"ok\":true}") } }
            return
        }
        guard let wv = s.webView else { return }
        wv.evaluateJavaScript(fillJs(e, p)) { r, _ in
            var l = log
            if let t = r as? String, t.contains("\"did\":[\"") { l.append(t) }
            else if let t = r as? String, l.isEmpty || l.last != t { l.append(t) }
            after(2) { autoFill(s, e, p, start, l) }
        }
    }

    /// v1.0.5: the app after the real sign-in: waits up to 60 seconds for the team to load.
    static func signedIn(_ vc: AppViewController) {
        let start = Date()
        func look() {
            let js = """
            JSON.stringify({ build: String(window._ppBuild || ''), href: location.href,
              signedIn: /^Bearer /.test(localStorage.getItem('fpl_session') || ''),
              teamIdSet: parseInt(localStorage.getItem('fpl_team_id') || '0', 10) > 0,
              squadShown: !!(window._currentSquad && window._currentSquad.picks && window._currentSquad.picks.length),
              errors: (window.__ppErrs || []).slice(0, 25) })
            """
            vc.webView.evaluateJavaScript(js) { r, _ in
                let t = (r as? String) ?? "{}"
                let waited = Int(Date().timeIntervalSince(start))
                if !t.contains("\"squadShown\":true") && waited < 60 { after(3) { look() }; return }
                after(4) {
                    snap("stage3.png")
                    var o: [String: Any] = [:]
                    if let d = t.data(using: .utf8), let j = try? JSONSerialization.jsonObject(with: d) as? [String: Any] { o = j }
                    o["mode"] = "signedin"; o["waitedSeconds"] = waited; o["coverShowing"] = vc.coverShowing; o["steps"] = vc.steps
                    write("stage3.json", jsonText(o))
                    after(10) { write("done.json", "{\"ok\":true}") }   // ten more seconds of film of the app signed in
                }
            }
        }
        after(5) { look() }
    }

    static func jsonText(_ o: [String: Any]) -> String {
        guard let d = try? JSONSerialization.data(withJSONObject: o), let t = String(data: d, encoding: .utf8) else { return "{}" }
        return t
    }

    static func received(_ vc: AppViewController, _ body: [String: Any]) {}
}
