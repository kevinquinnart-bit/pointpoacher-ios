// Point Poacher iPhone app v1.1.0 - NotificationService.swift
// The iPhone runs this for a moment when an alert arrives from the server, before showing it: the card is drawn from the
// alert's "art" and put on it. If anything is missing or takes too long, the alert shows as the server wrote it.
import UserNotifications

final class NotificationService: UNNotificationServiceExtension {
    private var give: ((UNNotificationContent) -> Void)?
    private var best: UNMutableNotificationContent?

    override func didReceive(_ request: UNNotificationRequest, withContentHandler handler: @escaping (UNNotificationContent) -> Void) {
        let n = (request.content.mutableCopy() as? UNMutableNotificationContent) ?? UNMutableNotificationContent()
        give = handler
        best = n
        guard let art = (n.userInfo["art"] as? String).flatMap({ Art(json: $0) }) else { finish(); return }
        DispatchQueue.global(qos: .userInitiated).async {
            let words = AlertCard.words(art)
            if !words.isEmpty { n.body = words }
            AlertLook.dress(n, AlertCard.build(art))
            DispatchQueue.main.async { self.finish() }
        }
    }

    override func serviceExtensionTimeWillExpire() { finish() }

    private func finish() {
        guard let give = give, let n = best else { return }
        self.give = nil
        give(n)
    }
}
