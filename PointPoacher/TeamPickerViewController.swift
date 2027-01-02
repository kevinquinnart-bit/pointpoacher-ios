// Point Poacher iPhone app v1.1.5 - TeamPickerViewController.swift
// Picking a first team on the FPL site, for an account that has none yet (Android startFplTeamPickerWebView). The site opens
// signed in, with the advisor's picks along the top to copy from. Done appears once FPL says the account has a team.
import UIKit
import WebKit

final class TeamPickerViewController: UIViewController, WKNavigationDelegate {
    var onDone: (() -> Void)?
    private let picks: [[String: Any]]
    private let site: WKWebsiteDataStore
    private let done = UIButton(type: .system)
    private let note = UILabel()
    private var strip: UIScrollView?
    private var checking = false
    private var gone = false

    init(site: WKWebsiteDataStore, picks: String) {
        self.site = site
        self.picks = (picks.data(using: .utf8).flatMap { try? JSONSerialization.jsonObject(with: $0) }) as? [[String: Any]] ?? []
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .fullScreen
    }
    required init?(coder: NSCoder) { fatalError("not used") }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    private static func words(_ t: String, _ size: CGFloat, _ c: UIColor = .white, _ w: UIFont.Weight = .semibold) -> UILabel {
        let l = UILabel()
        l.text = t; l.textColor = c; l.font = .systemFont(ofSize: size, weight: w); l.textAlignment = .center
        return l
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        let bar = UIColor(red: 0x28 / 255.0, green: 0x33 / 255.0, blue: 0x44 / 255.0, alpha: 1)
        view.backgroundColor = bar

        done.setTitle("Done", for: .normal)
        done.setTitleColor(UIColor(red: 0xEE / 255.0, green: 0x5A / 255.0, blue: 0x24 / 255.0, alpha: 1), for: .normal)
        done.titleLabel?.font = .systemFont(ofSize: 17, weight: .bold)
        done.isHidden = true
        done.addTarget(self, action: #selector(tapDone), for: .touchUpInside)
        note.text = "Waiting for your team"
        note.textColor = UIColor(white: 0.67, alpha: 1); note.font = .systemFont(ofSize: 12)
        let title = Self.words("Pick Your Team", 18)
        title.textAlignment = .left
        let head = UIStackView(arrangedSubviews: [title, note, done])
        head.spacing = 12; head.isLayoutMarginsRelativeArrangement = true
        head.layoutMargins = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        head.heightAnchor.constraint(equalToConstant: 48).isActive = true

        let cfg = WKWebViewConfiguration()
        cfg.websiteDataStore = site
        let wv = WKWebView(frame: .zero, configuration: cfg)
        wv.navigationDelegate = self
        var parts: [UIView] = [head]
        if !picks.isEmpty { parts += picksStrip() }
        parts.append(wv)
        let all = UIStackView(arrangedSubviews: parts)
        all.axis = .vertical
        all.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(all)
        NSLayoutConstraint.activate([
            all.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor), all.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            all.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor), all.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor)   // v1.1.5
        ])
        wv.load(URLRequest(url: URL(string: "https://fantasy.premierleague.com/squad-selection")!))
    }

    private func picksStrip() -> [UIView] {
        let toggle = UIButton(type: .system)
        toggle.setTitle("Advisor Picks: tap to show or hide", for: .normal)
        toggle.setTitleColor(.white, for: .normal)
        toggle.titleLabel?.font = .systemFont(ofSize: 13, weight: .bold)
        toggle.backgroundColor = UIColor(red: 0xE8 / 255.0, green: 0x65 / 255.0, blue: 0x0A / 255.0, alpha: 1)
        toggle.heightAnchor.constraint(equalToConstant: 40).isActive = true
        toggle.addTarget(self, action: #selector(tapPicks), for: .touchUpInside)
        let tint: [String: UIColor] = ["GK": UIColor(red: 0.98, green: 0.66, blue: 0.15, alpha: 1), "DEF": UIColor(red: 0.25, green: 0.73, blue: 0.31, alpha: 1),
                                       "MID": UIColor(red: 0.35, green: 0.65, blue: 1, alpha: 1), "FWD": UIColor(red: 0.97, green: 0.32, blue: 0.29, alpha: 1)]
        let row = UIStackView()
        row.spacing = 8; row.translatesAutoresizingMaskIntoConstraints = false
        for p in picks {
            let pos = Art.words(p["pos"])
            let name = Self.words(Art.words(p["name"]), 10)
            name.numberOfLines = 2
            let card = UIStackView(arrangedSubviews: [Self.words(pos, 9, tint[pos] ?? .lightGray), name,
                                                      Self.words("\u{00A3}\(Art.words(p["price"]))m", 9, .lightGray, .regular)])
            card.axis = .vertical; card.alignment = .fill; card.distribution = .equalCentering
            card.widthAnchor.constraint(equalToConstant: 64).isActive = true
            row.addArrangedSubview(card)
        }
        let s = UIScrollView()
        s.showsHorizontalScrollIndicator = false
        s.addSubview(row)
        s.heightAnchor.constraint(equalToConstant: 72).isActive = true
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: s.contentLayoutGuide.leadingAnchor, constant: 12),
            row.trailingAnchor.constraint(equalTo: s.contentLayoutGuide.trailingAnchor, constant: -12),
            row.topAnchor.constraint(equalTo: s.contentLayoutGuide.topAnchor, constant: 8),
            row.bottomAnchor.constraint(equalTo: s.contentLayoutGuide.bottomAnchor, constant: -8),
            row.heightAnchor.constraint(equalTo: s.frameLayoutGuide.heightAnchor, constant: -16)
        ])
        strip = s
        return [toggle, s]
    }

    @objc private func tapPicks() { UIView.animate(withDuration: 0.25) { self.strip?.isHidden.toggle() } }
    @objc private func tapDone() { gone = true; dismiss(animated: true) { [onDone] in onDone?() } }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        let h = action.request.url?.host ?? ""
        decisionHandler(h.isEmpty || h.hasSuffix("premierleague.com") || action.targetFrame?.isMainFrame == false ? .allow : .cancel)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        if checking { return }
        checking = true
        look()
    }

    /// Asks FPL every few seconds whether this account has a team yet.
    private func look() {
        let bearer = Store.shared.str("bearer_token")
        if gone || bearer.isEmpty { return }
        Task { @MainActor in
            let team = await Auth.me(bearer)?.entry ?? 0
            if team > 0 {
                Store.shared.set("team_id", team)
                self.note.isHidden = true
                self.done.isHidden = false
                return
            }
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            self.look()
        }
    }
}
