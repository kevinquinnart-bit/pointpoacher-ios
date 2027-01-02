// Point Poacher iPhone app v1.1.5 - AppViewController.swift
// The app: one full-screen web view showing https://app.pointpoacher.com, plus the same "NativeApp" bridge the
// Android app gives the page (MainActivity.kt addJavascriptInterface), so sign-in, account switching and renewal work
// the same way. Every screen, wording and fix lives on the server, so changes there show here with no new build.
//
// One difference from Android: on an iPhone the page can't wait for an answer from the app, so the answers the page
// reads at once (saved data, the boot sign-in, dark mode, version) are handed to the page before it starts, and kept
// up to date by the app.
import UIKit
import WebKit

let APP_URL = "https://app.pointpoacher.com"
let PP_BG = UIColor(red: 0x0E / 255.0, green: 0x3B / 255.0, blue: 0x22 / 255.0, alpha: 1)
/// v1.0.1: the bars above and below the page, the same dark colour as the Android app's (MainActivity.kt SYS_BAR #0e1620)
let PP_SYS_BAR = UIColor(red: 0x0E / 255.0, green: 0x16 / 255.0, blue: 0x20 / 255.0, alpha: 1)

/// Stops the web view holding on to the screen that owns it.
final class WeakHandler: NSObject, WKScriptMessageHandler {
    weak var target: WKScriptMessageHandler?
    init(_ t: WKScriptMessageHandler) { target = t }
    func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) {
        target?.userContentController(c, didReceive: m)
    }
}

final class AppViewController: UIViewController, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler {
    private(set) var webView: WKWebView!
    private var cover: UIView?
    private var bootBearer = ""
    private var bootUrl = ""
    private var injectedThisLoad = false
    private var pendingSwitchTeamId = 0
    private var mainDocFailed = false
    private let offline = OfflinePage()
    /// Showing the phone's own copy of the page, or its No connection page.
    private var fromCopy = false
    private var showingOffline = false
    private var refreshing = false
    /* v1.0.4: NEVER A SILENT GREEN SCREEN (Kevin, 1 Dec: signing in on the iPhone app "froze on a all green screen").
       Three places could leave a green screen up with nothing on it and no way out:
         - the page's own drawing process stopping (WebKit ends it under memory pressure): the web view shows its green
           backing and nothing else, and nothing reloaded it
         - a failed page load that wasn't a network failure: the start-up cover stayed up for good
         - a page load that never finished: no time limit
       Now the page is reloaded when its process stops, the cover lifts on every outcome, and if the page hasn't finished
       loading 45 seconds after opening, a panel says so, lists the last steps the app took, and offers Try again.
       Which of the three Kevin hit is not known; the steps list on that panel is there to show it next time. */
    private var finishedThisOpen = false
    private var openSerial = 0
    private var stuckPanel: UIView?
    private var lastProcessReload: Date?
    private(set) var steps: [String] = []
    func step(_ s: String) {
        let f = DateFormatter(); f.dateFormat = "HH:mm:ss"
        steps.append(f.string(from: Date()) + " " + s)
        if steps.count > 30 { steps.removeFirst(steps.count - 30) }
    }
    var coverShowing: Bool { cover != nil }
    let selfTest = ProcessInfo.processInfo.arguments.contains("-ppSelfTest")

    // v1.0.1: the status bar always sits on the dark bar, so its time and icons are always white (as on Android)
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = PP_SYS_BAR
        let cfg = WKWebViewConfiguration()
        cfg.websiteDataStore = .default()
        cfg.allowsInlineMediaPlayback = true
        cfg.mediaTypesRequiringUserActionForPlayback = []
        cfg.userContentController.add(WeakHandler(self), name: "pp")
        let wv = WKWebView(frame: view.bounds, configuration: cfg)
        wv.navigationDelegate = self
        wv.uiDelegate = self
        wv.isOpaque = false
        wv.backgroundColor = PP_BG
        wv.scrollView.backgroundColor = PP_BG
        wv.scrollView.contentInsetAdjustmentBehavior = .never
        wv.scrollView.bounces = false
        wv.scrollView.pinchGestureRecognizer?.isEnabled = false  // no zooming, as on Android
        wv.allowsBackForwardNavigationGestures = false
        wv.allowsLinkPreview = false
        if #available(iOS 16.4, *) { wv.isInspectable = selfTest }
        view.addSubview(wv)
        // v1.0.1: the page sits between the status bar and the home bar, as it does between Android's two system bars.
        // Drawn under the status bar (v1.0.0) the sign-in sheet's title ran under the camera cut-out.
        // v1.1.5: and clear of the sides too. The folding iPhone (iPhone Duo, closed) has its clock, battery and camera in a strip down the
        // right, and an app made with the iOS 27 tools is drawn under it. On every other iPhone held upright there is nothing at the sides.
        wv.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            wv.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            wv.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            wv.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            wv.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor)
        ])
        webView = wv
        NotificationCenter.default.addObserver(self, selector: #selector(onResume),
                                               name: UIApplication.willEnterForegroundNotification, object: nil)
        let al = Alerts.shared
        al.onStatus = { [weak self] st in self?.eval("window.__ppNotify='\(st)'") }
        al.onPushAddress = { [weak self] a in
            guard let self = self else { return }
            self.eval("window.__ppPush=\(self.q(a));try{window._ppPushToken&&window._ppPushToken(window.__ppPush)}catch(e){}")
        }
        al.begin()
        if selfTest { SelfTest.begin(self) }
        if ProcessInfo.processInfo.arguments.contains("-ppAlertsDemo") { SelfTest.demo() }
        #if DEBUG
        if SendTest.on { SendTest.begin(self) }
        #endif
        openApp(bearer: Store.shared.str("bearer_token"))
    }

    // MARK: opening the app page

    /// Opens the app page signed in as this bearer, or at the sign-in card when bearer is "" (Android showAppWebView;
    /// on Android an empty bearer goes to its own sign-in screen, here the page's sign-in card does that job).
    func openApp(bearer: String) {
        dismissSignInIfShown()
        removeStuckPanel()
        showCover()
        mainDocFailed = false
        injectedThisLoad = false
        finishedThisOpen = false
        fromCopy = false
        showingOffline = false
        openSerial += 1
        let serial = openSerial
        step(bearer.isEmpty ? "Opening the app (not signed in)" : "Opening the app (signed in)")
        DispatchQueue.main.asyncAfter(deadline: .now() + 45) { [weak self] in
            guard let self = self, self.openSerial == serial, !self.finishedThisOpen, !self.mainDocFailed else { return }
            self.step("Still not open after 45 seconds")
            self.showStuckPanel()
        }
        var url = APP_URL
        if bearer.isEmpty {
            bootBearer = ""
        } else {
            Store.shared.backfillAccounts(bearer: bearer)
            bootBearer = "Bearer " + bearer
            url = APP_URL + "?fpl_token=" + Auth.q(bootBearer)
        }
        bootUrl = url
        installBridge()
        webView.load(URLRequest(url: URL(string: url)!, cachePolicy: .reloadIgnoringLocalCacheData))
        setNeedsStatusBarAppearanceUpdate()
    }

    private func jsLiteral(_ obj: Any) -> String {
        guard let d = try? JSONSerialization.data(withJSONObject: obj), let s = String(data: d, encoding: .utf8) else { return "{}" }
        return s.replacingOccurrences(of: "\u{2028}", with: "\\u2028").replacingOccurrences(of: "\u{2029}", with: "\\u2029")
    }

    var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""
        return "\(v) (\(b))"
    }

    private func installBridge() {
        let ucc = webView.configuration.userContentController
        ucc.removeAllUserScripts()
        let boot: [String: Any] = ["bearer": bootBearer, "url": bootUrl,
                                   "night": traitCollection.userInterfaceStyle == .dark, "version": appVersion,
                                   "notify": Alerts.shared.status, "push": Store.shared.str("pp_push_address"), "canPush": Alerts.canPush]
        let js = """
        (function(){
          if (window.NativeApp) return;
          var D = \(jsLiteral(Store.shared.pageData()));
          var B = \(jsLiteral(boot));
          function post(m, a){ try { window.webkit.messageHandlers.pp.postMessage({ m: m, a: a || [] }); } catch (e) {} }
          function s(v){ return v == null ? '' : String(v); }
          window.__ppNight = !!B.night;
          window.__ppNotify = B.notify;
          window.__ppPush = B.push || '';
          function yes(){ return true; }
          window.__ppMirror = function(k, v){ if (v == null) delete D[k]; else D[k] = String(v); };
          window.NativeApp = {
            platform: 'ios',
            setData: function(k, v){ k = s(k); v = s(v); D[k] = v; post('setData', [k, v]); },
            getData: function(k){ var v = D[s(k)]; return v == null ? '' : v; },
            clearData: function(k){ k = s(k); delete D[k]; post('clearData', [k]); },
            getBootBearer: function(){ return B.bearer || ''; },
            getBootUrl: function(){ return B.url || ''; },
            getAppVersion: function(){ return B.version || ''; },
            isDevBuild: function(){ return false; },
            phoneIsNight: function(){ return !!window.__ppNight; },
            setAppTheme: function(t){ post('setAppTheme', [s(t)]); },
            signOut: function(){ post('signOut'); },
            addAccount: function(){ post('addAccount'); },
            switchAccount: function(e){ post('switchAccount', [s(e)]); },
            setActiveSession: function(b, e, t){ post('setActiveSession', [s(b), s(e), parseInt(t, 10) || 0]); },
            removeAccount: function(e){ post('removeAccount', [s(e)]); },
            purgeAllAccounts: function(){ post('purgeAllAccounts'); },
            rememberActiveAccount: function(){ post('rememberActiveAccount'); },
            refreshToken: function(){ post('refreshTokenFor', ['']); },
            refreshTokenFor: function(e){ post('refreshTokenFor', [s(e)]); },
            openRegistration: function(){ post('openRegistration'); },
            shareText: function(t){ post('shareText', [s(t)]); },
            retryOnline: function(){ post('retryOnline'); },
            offlineNoSave: function(){ post('offlineNoSave'); },
            openNetworkSettings: function(){ post('openSettings'); },
            openFplTeamPicker: function(){ post('openFplTeamPicker'); },
            notifyStatus: function(){ return window.__ppNotify; },
            requestNotifyPermission: function(){ post('requestNotifyPermission'); },
            openNotifySettings: function(){ post('openNotifySettings'); },
            setDeadlineReminders: function(j){ post('setDeadlineReminders', [s(j)]); },
            testDeadlineReminder: function(){
              if (window.__ppNotify !== 'granted') return window.__ppNotify;
              post('testDeadlineReminder');
              var d = new Date(Date.now() + 60000);
              return ('0' + d.getHours()).slice(-2) + ':' + ('0' + d.getMinutes()).slice(-2);
            },
            alertSoundSupported: yes, alertSoundPerType: yes, alertSoundPerReminder: yes,
            alertCards: yes, alertNameLine: yes, alertBoards: yes, alertPictures: yes,
            warmArt: function(c){ post('warmArt', [s(c)]); },
            onEvent: function(){}, trace: function(){}, onSignInDetected: function(){}
          };
          if (B.canPush) window.NativeApp.getPushToken = function(){ return window.__ppPush; };
        })();
        """
        ucc.addUserScript(WKUserScript(source: js, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        if selfTest {
            ucc.addUserScript(WKUserScript(source: SelfTest.errorCatcher, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        }
        #if DEBUG
        if SendTest.on { ucc.addUserScript(WKUserScript(source: SendTest.pageScript, injectionTime: .atDocumentStart, forMainFrameOnly: true)) }
        #endif
    }

    func eval(_ js: String) { webView.evaluateJavaScript(js, completionHandler: nil) }

    private func q(_ s: String) -> String { jsLiteral([s]).dropFirst().dropLast().description }

    // MARK: the bridge

    func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any], let m = body["m"] as? String else { return }
        let a = body["a"] as? [Any] ?? []
        func arg(_ i: Int) -> String { i < a.count ? "\(a[i])" : "" }
        let st = Store.shared
        switch m {
        case "setData": st.setPage(arg(0), arg(1))
        case "clearData": st.clearPage(arg(0))
        case "setAppTheme":
            let t = arg(0)
            st.set("pp_theme", t == "light" ? "light" : (t == "auto" ? "auto" : "dark"))
            setNeedsStatusBarAppearanceUpdate()
        case "signOut":
            Accounts.signOut()
            openApp(bearer: "")
        case "addAccount":
            Accounts.stashForAdd()
            showSignIn(signIn: true)
        case "openRegistration":
            showSignIn(signIn: false)
        case "switchAccount":
            if let r = Accounts.switchTo(arg(0)) {
                pendingSwitchTeamId = r.1
                openApp(bearer: r.0)
            } else {
                showSignIn(signIn: true)
            }
        case "setActiveSession":
            Accounts.setActiveSession(bearer: arg(0), email: arg(1), teamId: (a.count > 2 ? (a[2] as? Int) : nil) ?? Int(arg(2)) ?? 0)
        case "removeAccount": Accounts.remove(arg(0))
        case "purgeAllAccounts":
            Accounts.purgeAll()
            eval("window.__ppMirror&&window.__ppMirror('fpl_accounts',null)")
        case "rememberActiveAccount": Accounts.rememberActive()
        case "refreshTokenFor": refreshFor(arg(0))
        case "shareText":
            let vc = UIActivityViewController(activityItems: [String(arg(0).prefix(2000))], applicationActivities: nil)
            vc.popoverPresentationController?.sourceView = view
            present(vc, animated: true)
        case "retryOnline": retry()
        case "offlineNoSave": mainDocFailed = true; showOffline()
        case "openFplTeamPicker": showTeamPicker()
        case "requestNotifyPermission":
            Alerts.shared.ask { [weak self] st in
                self?.eval("window.__ppNotify='\(st)';try{window._ppAlertsPermResult&&window._ppAlertsPermResult('\(st)')}catch(e){}")
            }
        case "openNotifySettings": Alerts.shared.openSettings()
        case "setDeadlineReminders": Alerts.shared.setReminders(arg(0))
        case "testDeadlineReminder": Alerts.shared.test()
        case "warmArt": AlertArt.warm(arg(0).components(separatedBy: ","))
        case "openSettings":
            if let u = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(u) }
        case "selfTest": SelfTest.received(self, body)
        #if DEBUG
        case "sendTest": if SendTest.on { SendTest.say(arg(0), self) }
        #endif
        default: break
        }
    }

    /// Android refreshTokenFor + finishRefresh: one renewal at a time, reported to the page exactly once.
    private func refreshFor(_ email: String) {
        if refreshing { return }
        refreshing = true
        Task { @MainActor in
            let (ok, payload) = await Accounts.renew(email)
            self.refreshing = false
            self.eval("window.__ppMirror&&window.__ppMirror('fpl_accounts',\(self.q(Store.shared.getPage("fpl_accounts"))))")
            if ok {
                self.eval("if(window._onTokenRefreshed)window._onTokenRefreshed(\(self.q(payload)));")
            } else {
                self.eval("if(window._onTokenRefreshFailed)window._onTokenRefreshFailed(\(self.q(payload)));")
            }
        }
    }

    // MARK: sign-in page

    /// The sign-in page's own site data, kept while the app is open so the FPL site opens signed in for picking a first team.
    private var siteOfSignIn: WKWebsiteDataStore?

    private func showTeamPicker() {
        let vc = TeamPickerViewController(site: siteOfSignIn ?? .nonPersistent(), picks: Store.shared.getPage("advisor_squad"))
        vc.onDone = { [weak self] in self?.openApp(bearer: Store.shared.str("bearer_token")) }
        present(vc, animated: true)
    }

    func showSignIn(signIn: Bool) {
        if signIn { Store.shared.remove("saved_email"); Store.shared.remove("saved_password") }
        Store.shared.remove("bearer_token")
        Store.shared.remove("team_id")
        let vc = SignInViewController(signIn: signIn)
        step(signIn ? "Sign in tapped" : "Create account tapped")
        vc.onStep = { [weak self] s in self?.step(s) }
        vc.onDone = { [weak self] bearer in self?.openApp(bearer: bearer) }
        vc.onCancel = { [weak self] in
            guard let self = self else { return }
            self.step("Back tapped on the sign-in page")
            let st = Store.shared
            // Android goBack: a cancelled sign-in goes back to the account in use before it, when there is one
            if signIn || st.bool("reg_cancel_restores") {
                let prev = Accounts.restorePrevious()
                self.openApp(bearer: prev)
            } else {
                self.openApp(bearer: "")
            }
        }
        vc.modalPresentationStyle = .fullScreen
        siteOfSignIn = vc.site
        if presentedViewController != nil { dismiss(animated: false) }
        present(vc, animated: true)
        if selfTest { SelfTest.signInShown(vc) }
    }

    private func dismissSignInIfShown() {
        if presentedViewController is SignInViewController { dismiss(animated: true) }
    }

    // MARK: start-up screen and no-signal page

    private func showCover() {
        if cover != nil { return }
        let c = UIView(frame: view.bounds)
        c.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        c.backgroundColor = UIColor(named: "LaunchBackground") ?? PP_BG
        let img = UIImageView(image: UIImage(named: "LaunchMark"))
        img.contentMode = .scaleAspectFit
        img.translatesAutoresizingMaskIntoConstraints = false
        c.addSubview(img)
        NSLayoutConstraint.activate([
            img.centerXAnchor.constraint(equalTo: c.centerXAnchor),
            img.centerYAnchor.constraint(equalTo: c.centerYAnchor),
            img.widthAnchor.constraint(equalToConstant: 200),
            img.heightAnchor.constraint(equalToConstant: 200)
        ])
        view.addSubview(c)
        cover = c
    }

    private func liftCover() {
        guard let c = cover else { return }
        cover = nil
        UIView.animate(withDuration: 0.25, animations: { c.alpha = 0 }, completion: { _ in c.removeFromSuperview() })
    }

    private var night: Bool {
        let t = Store.shared.str("pp_theme")
        return t == "light" ? false : (t == "dark" ? true : traitCollection.userInterfaceStyle != .light)
    }

    /// The app couldn't load: this phone's own copy of it with the saved team, or the No connection page.
    private func openOffline() {
        if !fromCopy, let page = offline.saved {
            fromCopy = true
            mainDocFailed = false
            step("No connection: opening the copy kept on this phone")
            installBridge()
            webView.loadSimulatedRequest(URLRequest(url: URL(string: APP_URL + "/")!), responseHTML: page)
            return
        }
        showOffline()
    }

    private func showOffline() {
        showingOffline = true
        webView.loadHTMLString(offline.html(night: night), baseURL: nil)
        liftCover()
        offline.waitForSignal { [weak self] in
            guard let self = self, self.showingOffline else { return }
            self.offline.stopWaiting()
            self.retry()
        }
    }

    private func retry() {
        offline.tried()
        openApp(bearer: Store.shared.str("bearer_token"))
    }

    @objc private func onResume() {
        Alerts.shared.refresh()
        eval("try{window._ppCheckForUpdate&&window._ppCheckForUpdate('resume')}catch(e){}")
    }

    override func traitCollectionDidChange(_ previous: UITraitCollection?) {
        super.traitCollectionDidChange(previous)
        eval("window.__ppNight=\(traitCollection.userInterfaceStyle == .dark ? "true" : "false");try{window._ppPhoneThemeChanged&&window._ppPhoneThemeChanged()}catch(e){}")
        setNeedsStatusBarAppearanceUpdate()
    }

    // MARK: navigation

    private func isAppHost(_ url: URL) -> Bool {
        guard let h = url.host else { return false }
        return h == "app.pointpoacher.com" || h.hasSuffix("kquinn70.workers.dev")
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = action.request.url else { decisionHandler(.cancel); return }
        let scheme = url.scheme?.lowercased() ?? ""
        if scheme == "about" || scheme == "data" || scheme == "blob" || scheme == "javascript" { decisionHandler(.allow); return }
        if action.targetFrame?.isMainFrame == false { decisionHandler(.allow); return }
        if isAppHost(url) {
            installBridge()   // a reload of the page gets the saved data as it is now, not as it was at the first load
            decisionHandler(.allow)
            return
        }
        // anything else opens outside the app, as on Android (openUrlExternally)
        UIApplication.shared.open(url)
        decisionHandler(.cancel)
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        step("Loading " + (webView.url?.host ?? "page"))
    }

    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
        step("Page arriving")
        if !mainDocFailed {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in self?.liftCover() }
        }
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        let e = error as NSError
        step("Load stopped: \(e.domain == NSURLErrorDomain ? "network" : "web view") \(e.code)")
        if e.code == NSURLErrorCancelled && e.domain == NSURLErrorDomain { return }   // replaced by a newer load
        // only a real network failure means no signal; a link sent out to Safari also lands here, and is not one
        if e.domain != NSURLErrorDomain { liftCover(); return }   // v1.0.4: was a plain return, which could leave the cover up for good
        mainDocFailed = true
        openOffline()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        let e = error as NSError
        step("Page stopped: \(e.domain == NSURLErrorDomain ? "network" : "web view") \(e.code)")
        liftCover()
    }

    /// v1.0.4: the page's drawing process was ended by the phone. Reload it once; a second time inside a minute shows the panel.
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        step("Page process stopped by the phone")
        if let t = lastProcessReload, Date().timeIntervalSince(t) < 60 { liftCover(); showStuckPanel(); return }
        lastProcessReload = Date()
        openApp(bearer: Store.shared.str("bearer_token"))
    }

    // MARK: v1.0.4 the "hasn't opened" panel

    private func removeStuckPanel() { stuckPanel?.removeFromSuperview(); stuckPanel = nil }

    @objc private func tapTryAgain() {
        step("Try again tapped")
        openApp(bearer: Store.shared.str("bearer_token"))
    }

    private func showStuckPanel() {
        removeStuckPanel()
        let p = UIView(frame: view.bounds)
        p.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        p.backgroundColor = PP_SYS_BAR
        let stack = UIStackView()
        stack.axis = .vertical; stack.spacing = 14; stack.alignment = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        let t = UILabel(); t.text = "Point Poacher hasn't opened"; t.textColor = .white
        t.font = .systemFont(ofSize: 20, weight: .bold); t.textAlignment = .center
        let m = UILabel(); m.text = "Tap Try again. If this keeps happening, a screenshot of this screen shows us where it stopped."
        m.textColor = UIColor(white: 0.85, alpha: 1); m.font = .systemFont(ofSize: 14); m.numberOfLines = 0; m.textAlignment = .center
        let b = UIButton(type: .system); b.setTitle("Try again", for: .normal); b.setTitleColor(.white, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 17, weight: .bold)
        b.backgroundColor = UIColor(red: 0xD9 / 255.0, green: 0x54 / 255.0, blue: 0x1F / 255.0, alpha: 1); b.layer.cornerRadius = 12
        b.heightAnchor.constraint(equalToConstant: 50).isActive = true
        b.addTarget(self, action: #selector(tapTryAgain), for: .touchUpInside)
        b.accessibilityIdentifier = "ppTryAgain"
        let log = UILabel(); log.text = "Last steps:\n" + steps.suffix(10).joined(separator: "\n")
        log.textColor = UIColor(white: 0.65, alpha: 1); log.font = .monospacedSystemFont(ofSize: 11, weight: .regular); log.numberOfLines = 0
        [t, m, b, log].forEach { stack.addArrangedSubview($0) }
        p.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: p.leadingAnchor, constant: 28),
            stack.trailingAnchor.constraint(equalTo: p.trailingAnchor, constant: -28),
            stack.centerYAnchor.constraint(equalTo: p.centerYAnchor)
        ])
        view.addSubview(p)
        stuckPanel = p
    }

    /// Android onPageFinished: once per load, the sign-in and the saved data are put back into the page's storage.
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        liftCover()
        guard let u = webView.url, isAppHost(u), !injectedThisLoad else { return }
        finishedThisOpen = true
        if !fromCopy { offline.opened(); offline.keep() }
        removeStuckPanel()
        step("Page open")
        injectedThisLoad = true
        let st = Store.shared
        let teamId = st.int("team_id")
        let sw = pendingSwitchTeamId
        pendingSwitchTeamId = 0
        var restore = ""
        for (k, v) in st.pageData() where (k.hasPrefix("fpl_") || k.hasPrefix("pp_")) && !v.isEmpty {
            if k == "fpl_team_id" || k == "fpl_session" || k == "fpl_token" { continue }
            restore += "try{localStorage.setItem(\(q(k)),\(q(v)));}catch(_e){}"
        }
        let token = bootBearer
        let js = """
        (function(){
          var token = \(q(token));
          if (token && token !== 'Bearer' && token !== 'Bearer ') {
            var bearer = token.indexOf('Bearer ') === 0 ? token : 'Bearer ' + token;
            localStorage.setItem('fpl_session', bearer); localStorage.setItem('fpl_token', bearer); window._fplSession = bearer;
          }
          var em = \(q(st.str("saved_email")));
          if (em) localStorage.setItem('fpl_saved_email', em);
          try { var t = localStorage.getItem('fpl_team_id'); if ((!t || t === '0' || t === 'null') && \(teamId) > 0) localStorage.setItem('fpl_team_id', '\(teamId)'); } catch(_e) {}
          \(sw > 0 ? "try{localStorage.setItem('fpl_team_id','\(sw)');}catch(_e){}" : "")
          \(restore)
          window._fplSessionInjected = true;
        })();
        """
        webView.evaluateJavaScript(js) { [weak self] _, _ in
            Alerts.shared.onOpen = { [weak self] go in
                self?.eval("try{window._ppGo&&window._ppGo('\(go)')}catch(e){}")
                #if DEBUG
                if let vc = self { SelfTest.went(go, vc) }
                #endif
            }
            Alerts.shared.deliver()
            guard let self = self, self.selfTest else { return }
            SelfTest.pageLoaded(self)
        }
    }

    // MARK: pop-ups from the page

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let u = action.request.url { UIApplication.shared.open(u) }
        return nil
    }

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let ac = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
        presentAlert(ac) { completionHandler() }
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        let ac = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(false) })
        ac.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) })
        presentAlert(ac) { completionHandler(false) }
    }

    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (String?) -> Void) {
        let ac = UIAlertController(title: nil, message: prompt, preferredStyle: .alert)
        ac.addTextField { $0.text = defaultText }
        ac.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(nil) })
        ac.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(ac.textFields?.first?.text) })
        presentAlert(ac) { completionHandler(nil) }
    }

    /// A page pop-up must always be answered, or the page freezes; when one can't be shown it is answered at once.
    private func presentAlert(_ ac: UIAlertController, otherwise: () -> Void) {
        if presentedViewController == nil && view.window != nil { present(ac, animated: true) } else { otherwise() }
    }
}
