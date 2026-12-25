// Point Poacher iPhone app v1.1.0 - AlertLook.swift
// What every Point Poacher alert has in common on an iPhone: its card as the picture, the referee's whistle or silence as
// the person chose on the Alerts page, and one stack for them all.
import UIKit
import UserNotifications

enum AlertLook {
    /// Puts the card on an alert. The picture is shown whole when the alert is opened, its thumb part before that.
    static func dress(_ n: UNMutableNotificationContent, _ card: AlertCard?) {
        n.threadIdentifier = "pp_alerts"
        guard let card = card, let png = card.picture.pngData() else { return }
        let f = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".png")
        let s = card.picture.size
        let t = card.thumb.intersection(CGRect(origin: .zero, size: s))
        let part = CGRect(x: t.minX / s.width, y: t.minY / s.height, width: t.width / s.width, height: t.height / s.height)
        do {
            try png.write(to: f)
            n.attachments = [try UNNotificationAttachment(identifier: "card", url: f,
                options: [UNNotificationAttachmentOptionsThumbnailClippingRectKey: part.dictionaryRepresentation])]
        } catch {}
    }

    static func sound(_ on: Bool) -> UNNotificationSound? { on ? UNNotificationSound(named: UNNotificationSoundName("pp_whistle.wav")) : nil }

    /// Whether this kind of alert sounds: its own switch on the Alerts page, or the one for them all (Android soundOn).
    static func soundOn(_ saved: String, _ kind: String) -> Bool {
        guard let d = saved.data(using: .utf8), let o = try? JSONSerialization.jsonObject(with: d) as? [String: Any] else { return true }
        let all = o["sound"] as? Bool ?? true, each = o["snd"] as? [String: Any] ?? [:]
        if !kind.isEmpty, let v = each[kind] as? Bool { return v }
        if kind.hasPrefix("dl"), let v = each["deadline"] as? Bool { return v }
        return all
    }

    /// The Alerts page's name for the kind of alert the server sent.
    static func soundKind(_ kind: String) -> String {
        switch kind {
        case "pts", "live": return "goals"
        case "news", "presser": return "news"
        case "ko", "price", "plan", "review", "league", "pred": return kind
        default: return ""
        }
    }
}
