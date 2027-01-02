// Point Poacher iPhone app v1.1.4 - Alerts.swift
// Alerts on the iPhone, answering the app page's Alerts screen the way the Android app does (PpReminders and
// PpMessagingService in MainActivity.kt): asking to show them, deadline reminders set on the phone itself, a test, and
// what a tap opens. Alerts from the server need Apple's push service, which comes with the paid Apple account: the app asks
// Apple for its address only in a build made with one (PPPush in Info.plist), and hands it to the page when it has it.
import UIKit
import UserNotifications

final class Alerts: NSObject, UNUserNotificationCenterDelegate {
    static let shared = Alerts()
    private let centre = UNUserNotificationCenter.current()
    /// "needs" (not asked yet), "granted" or "off", as the page reads it.
    private(set) var status = "needs"
    var onStatus: ((String) -> Void)?
    var onPushAddress: ((String) -> Void)?
    /// A tap on an alert asks the page to open something, e.g. a match's line-ups.
    var onOpen: ((String) -> Void)?
    private var waiting: String?

    static let canPush = Bundle.main.object(forInfoDictionaryKey: "PPPush") as? String == "YES"

    func begin() {
        centre.delegate = self
        refresh()
    }

    private static func name(_ s: UNAuthorizationStatus) -> String {
        switch s {
        case .notDetermined: return "needs"
        case .denied: return "off"
        default: return "granted"
        }
    }

    func refresh(_ then: ((String) -> Void)? = nil) {
        centre.getNotificationSettings { s in
            let now = Alerts.name(s.authorizationStatus)
            DispatchQueue.main.async {
                if now != self.status { self.status = now; self.onStatus?(now) }
                if now == "granted" && Alerts.canPush { UIApplication.shared.registerForRemoteNotifications() }
                then?(now)
            }
        }
    }

    /// Asks once; after a no, only the phone's own settings can change it. quietly: no question, for the build's own checks.
    func ask(quietly: Bool = false, _ then: @escaping (String) -> Void) {
        centre.requestAuthorization(options: quietly ? [.alert, .sound, .badge, .provisional] : [.alert, .sound, .badge]) { _, _ in
            DispatchQueue.main.async { self.refresh(then) }
        }
    }

    func openSettings() {
        var s = UIApplication.openSettingsURLString
        if #available(iOS 16.0, *) { s = UIApplication.openNotificationSettingsURLString }
        if let u = URL(string: s) { UIApplication.shared.open(u) }
    }

    // MARK: deadline reminders

    private static let mark = "pp_deadline_"
    /// One set at a time and in the order they came: the page can send its reminders twice in a moment, and the last must win.
    private let turn = DispatchQueue(label: "pp.reminders", qos: .utility)
    private var latest = 0

    /// What the page last sent: { on, offsets: [minutes before], deadlines: [{ gw, at }] }. Everything set before is taken off
    /// first. An iPhone keeps at most 64 waiting, far more than six deadlines at a few times each.
    func setReminders(_ json: String) {
        Store.shared.set("pp_deadline_reminders", json)
        let saved = Store.shared.getPage("pp_alerts")
        let o = (json.data(using: .utf8).flatMap { try? JSONSerialization.jsonObject(with: $0) }) as? [String: Any] ?? [:]
        latest += 1
        let mine = latest
        turn.async {
            self.takeOff()
            guard o["on"] as? Bool == true else { return }
            let before = (o["offsets"] as? [Any] ?? []).compactMap { ($0 as? NSNumber)?.intValue }.filter { $0 > 0 }
            for d in o["deadlines"] as? [[String: Any]] ?? [] {
                guard let gw = (d["gw"] as? NSNumber)?.intValue, let ms = (d["at"] as? NSNumber)?.doubleValue, gw > 0 else { continue }
                let at = Date(timeIntervalSince1970: ms / 1000)
                for m in before {
                    // A newer set has come: this one is out of date.
                    if DispatchQueue.main.sync(execute: { self.latest != mine }) { return }
                    self.set(gw, m, at, sound: AlertLook.soundOn(saved, "dl\(m)"))
                }
            }
        }
    }

    private func takeOff() {
        let done = DispatchSemaphore(value: 0)
        centre.getPendingNotificationRequests { all in
            self.centre.removePendingNotificationRequests(withIdentifiers: all.map(\.identifier).filter { $0.hasPrefix(Alerts.mark) })
            done.signal()
        }
        _ = done.wait(timeout: .now() + 5)
    }

    private func set(_ gw: Int, _ mins: Int, _ at: Date, sound: Bool) {
        let go = at.addingTimeInterval(-Double(mins) * 60).timeIntervalSinceNow
        if go <= 1 { return }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_GB"); f.dateFormat = "EEE d MMM, HH:mm"
        let when = f.string(from: at), t = AlertCard.left(mins)
        let n = UNMutableNotificationContent()
        n.title = "GW\(gw) DEADLINE IN \(t.figure) \(t.unit)"
        n.body = "Deadline \(when). Make your transfers and set your captain before then."
        n.sound = AlertLook.sound(sound)
        AlertLook.dress(n, AlertCard.deadline(gw: gw, mins: mins, when: when, test: false))
        add(Alerts.mark + "\(gw)_\(mins)", n, go)
    }

    private func add(_ id: String, _ n: UNNotificationContent, _ seconds: TimeInterval) {
        centre.add(UNNotificationRequest(identifier: id, content: n, trigger: UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)))
    }

    /// One reminder a minute from now, marked as a test.
    func test(in seconds: TimeInterval = 60) {
        let n = UNMutableNotificationContent()
        n.title = "TEST \u{00B7} DEADLINE REMINDER"
        n.body = "Deadline reminders are working. You will get one like this before each gameweek deadline."
        n.sound = AlertLook.sound(AlertLook.soundOn(Store.shared.getPage("pp_alerts"), "deadline"))
        AlertLook.dress(n, AlertCard.deadline(gw: 0, mins: 0, when: "", test: true))
        add("pp_test", n, seconds)
    }

    /// How many deadline reminders are waiting on this phone.
    func waitingReminders(_ then: @escaping (Int) -> Void) {
        centre.getPendingNotificationRequests { all in
            let n = all.filter { $0.identifier.hasPrefix(Alerts.mark) }.count
            DispatchQueue.main.async { then(n) }
        }
    }

    // MARK: alerts from the server

    func gotAddress(_ token: Data) {
        #if DEBUG
        let where_ = "s"
        #else
        let where_ = "p"
        #endif
        let a = "a|" + token.map { String(format: "%02x", $0) }.joined() + "|" + where_
        Store.shared.set("pp_push_address", a)
        onPushAddress?(a)
    }

    // MARK: showing and tapping

    func userNotificationCenter(_ c: UNUserNotificationCenter, willPresent n: UNNotification,
                                withCompletionHandler done: @escaping (UNNotificationPresentationOptions) -> Void) {
        done([.banner, .list, .sound])
    }

    func userNotificationCenter(_ c: UNUserNotificationCenter, didReceive r: UNNotificationResponse, withCompletionHandler done: @escaping () -> Void) {
        tapped(r)
        done()
    }

    /// v1.1.4: a tap that opens the app can be told twice, here and as the window is made (SceneDelegate). The first counts.
    private var lastTap = ""
    func tapped(_ r: UNNotificationResponse) {
        let one = "\(r.notification.request.identifier) \(r.notification.date.timeIntervalSince1970)"
        if one == lastTap { return }
        lastTap = one
        let u = r.notification.request.content.userInfo
        if let s = u["url"] as? String, s.hasPrefix("https://"), let link = URL(string: s) {
            openLink(link)
        } else if let go = u["go"] as? String, go.range(of: "^[a-z]{2}:[0-9:]{1,24}$", options: .regularExpression) != nil {
            waiting = go
            deliver()
        }
    }

    /// The phone opens another app's page only for an app that is on the screen, which this one is not yet when the tap opened it.
    private func openLink(_ u: URL) {
        if UIApplication.shared.applicationState == .active { UIApplication.shared.open(u); return }
        var up: NSObjectProtocol?
        up = NotificationCenter.default.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { _ in
            if let x = up { NotificationCenter.default.removeObserver(x); up = nil; UIApplication.shared.open(u) }
        }
    }

    /// Hands a waiting tap to the page, now or once the page has opened.
    func deliver() {
        guard let go = waiting, let f = onOpen else { return }
        waiting = nil
        f(go)
    }
}
