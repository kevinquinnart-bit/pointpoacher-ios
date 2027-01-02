// Point Poacher iPhone app v1.1.5 - SignInViewController.swift
// The Premier League's own sign-in (or create-an-account) page, full screen, with a Back bar on top - the iPhone copy of
// the Android app's sign-in screen (MainActivity.kt beginRegistrationAuth). It starts clean every time (no cookies from
// an earlier sign-in), so it can never quietly sign in as the account used before. When the Premier League hands back
// its one-time code, the code is swapped for a sign-in and the app opens on that account.
import UIKit
import WebKit

final class SignInViewController: UIViewController, WKNavigationDelegate, WKUIDelegate {
    let signIn: Bool
    var onDone: ((String) -> Void)?
    var onCancel: (() -> Void)?
    var onStep: ((String) -> Void)?   // v1.0.4: each step goes on the app's steps list (no codes or sign-ins are written)
    private(set) var webView: WKWebView!
    /// Clean every time: Android clears every cookie first for the same reason.
    let site = WKWebsiteDataStore.nonPersistent()
    private let pkce = Auth.makePkce()
    private var codeTaken = false
    private let titleLabel = UILabel()
    private let spinner = UIActivityIndicatorView(style: .medium)
    private let errorLabel = UILabel()

    init(signIn: Bool) {
        self.signIn = signIn
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("not used") }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        let barColor = UIColor(red: 0x28 / 255.0, green: 0x33 / 255.0, blue: 0x44 / 255.0, alpha: 1)   // Android APP_BG #283344
        view.backgroundColor = barColor

        let bar = UIView()
        bar.backgroundColor = barColor
        bar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bar)

        let back = UIButton(type: .system)
        back.setTitle("\u{2039} Back", for: .normal)
        back.setTitleColor(UIColor(red: 0xEE / 255.0, green: 0x5A / 255.0, blue: 0x24 / 255.0, alpha: 1), for: .normal)
        back.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        back.addTarget(self, action: #selector(tapBack), for: .touchUpInside)
        back.translatesAutoresizingMaskIntoConstraints = false
        back.accessibilityIdentifier = "ppSignInBack"
        bar.addSubview(back)

        titleLabel.text = signIn ? "Sign In" : "Create FPL Account"
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        bar.addSubview(titleLabel)

        spinner.color = .white
        spinner.hidesWhenStopped = true
        spinner.translatesAutoresizingMaskIntoConstraints = false
        bar.addSubview(spinner)

        let cfg = WKWebViewConfiguration()
        cfg.websiteDataStore = site
        let wv = WKWebView(frame: .zero, configuration: cfg)
        wv.navigationDelegate = self
        wv.uiDelegate = self
        wv.allowsBackForwardNavigationGestures = true
        wv.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(wv)
        webView = wv

        errorLabel.textColor = .white
        errorLabel.backgroundColor = UIColor(red: 0.75, green: 0.15, blue: 0.15, alpha: 0.95)
        errorLabel.numberOfLines = 0
        errorLabel.textAlignment = .center
        errorLabel.font = .systemFont(ofSize: 14, weight: .medium)
        errorLabel.isHidden = true
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(errorLabel)

        NSLayoutConstraint.activate([
            bar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            bar.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),   // v1.1.5: clear of the folding iPhone's side strip
            bar.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            bar.heightAnchor.constraint(equalToConstant: 48),
            back.leadingAnchor.constraint(equalTo: bar.leadingAnchor, constant: 12),
            back.centerYAnchor.constraint(equalTo: bar.centerYAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: back.trailingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: bar.centerYAnchor),
            spinner.trailingAnchor.constraint(equalTo: bar.trailingAnchor, constant: -16),
            spinner.centerYAnchor.constraint(equalTo: bar.centerYAnchor),
            wv.topAnchor.constraint(equalTo: bar.bottomAnchor),
            wv.leadingAnchor.constraint(equalTo: bar.leadingAnchor),
            wv.trailingAnchor.constraint(equalTo: bar.trailingAnchor),
            wv.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            errorLabel.topAnchor.constraint(equalTo: bar.bottomAnchor),
            errorLabel.leadingAnchor.constraint(equalTo: bar.leadingAnchor),
            errorLabel.trailingAnchor.constraint(equalTo: bar.trailingAnchor),
            errorLabel.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
        ])

        spinner.startAnimating()
        wv.load(URLRequest(url: Auth.authorizeUrl(pkce, signIn: signIn)))
    }

    @objc private func tapBack() {
        if codeTaken { return }
        dismiss(animated: true) { [onCancel] in onCancel?() }
    }

    private func fail(_ msg: String) {
        spinner.stopAnimating()
        titleLabel.text = signIn ? "Sign In" : "Create FPL Account"
        errorLabel.text = msg
        errorLabel.isHidden = false
        codeTaken = false
        webView.load(URLRequest(url: Auth.authorizeUrl(pkce, signIn: signIn)))
    }

    // The Premier League sends the browser back to fantasy.premierleague.com/?code=... : that is the finish line.
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = action.request.url else { decisionHandler(.cancel); return }
        let s = url.absoluteString
        if s.hasPrefix(Auth.redirectUri),
           let code = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first(where: { $0.name == "code" })?.value,
           !code.isEmpty {
            decisionHandler(.cancel)
            if codeTaken { return }   // the code is swapped once (Android v1.79)
            codeTaken = true
            onStep?("Premier League sign-in done, swapping the code")
            errorLabel.isHidden = true
            titleLabel.text = "Signing in..."
            spinner.startAnimating()
            let verifier = pkce.verifier
            Task { @MainActor in
                do {
                    let t = try await Auth.exchange(code: code, verifier: verifier)
                    self.onStep?("Sign-in received")
                    let me = await Auth.me(t.access)
                    self.onStep?(me == nil ? "FPL account details not reached" : "FPL account found (team \(me!.entry > 0 ? "yes" : "none"))")
                    let bearer = Accounts.completeSignIn(t, me)
                    self.dismiss(animated: true) { [onDone] in onDone?(bearer) }
                } catch Auth.AuthError.refused(let why) {
                    self.onStep?("Sign-in refused: " + why)
                    self.fail("The Premier League didn't accept that sign-in (\(why)). Please try again.")
                } catch {
                    self.onStep?("Sign-in swap failed: network")
                    self.fail("Couldn't reach the Premier League. Check your signal and try again.")
                }
            }
            return
        }
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        if !codeTaken { spinner.startAnimating() }
    }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        if !codeTaken { spinner.stopAnimating() }
        onStep?("Sign-in page: " + (webView.url?.host ?? "?") + (webView.url?.path ?? ""))
    }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        let e = error as NSError
        onStep?("Sign-in page load stopped: \(e.domain == NSURLErrorDomain ? "network" : "web view") \(e.code)")
        if codeTaken || e.domain != NSURLErrorDomain || e.code == NSURLErrorCancelled { return }
        spinner.stopAnimating()
        errorLabel.text = "Couldn't open the Premier League sign-in page. Check your signal, then tap Back and try again."
        errorLabel.isHidden = false
    }

    // links that open a new window (terms, privacy) stay in this page
    /// v1.0.4: the sign-in page's drawing process stopped; load the page again rather than leave it blank.
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        onStep?("Sign-in page process stopped by the phone")
        if !codeTaken { webView.load(URLRequest(url: Auth.authorizeUrl(pkce, signIn: signIn))) }
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if action.targetFrame == nil { webView.load(action.request) }
        return nil
    }
}
