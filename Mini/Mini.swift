// A tiny app that asks to show alerts and sends itself a plain one, to tell a fault in ours from one in the simulated iPhone. On this branch only.
import UIKit
import UserNotifications

@main final class AppDelegate: UIResponder, UIApplicationDelegate {}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private let label = UILabel()
    private let t0 = Date()
    private func say(_ s: String) {
        DispatchQueue.main.async {
            self.label.text = (self.label.text ?? "") + "\n\(Int(Date().timeIntervalSince(self.t0)))s " + s
            let u = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("mini.txt")
            try? (self.label.text ?? "").write(to: u, atomically: true, encoding: .utf8)
        }
    }
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let s = scene as? UIWindowScene else { return }
        let w = UIWindow(windowScene: s), vc = UIViewController(), c = UNUserNotificationCenter.current()
        vc.view.backgroundColor = .white
        label.frame = CGRect(x: 20, y: 120, width: 340, height: 500); label.numberOfLines = 0; label.textColor = .black
        vc.view.addSubview(label)
        w.rootViewController = vc; w.makeKeyAndVisible(); window = w
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            self.say("asking")
            c.requestAuthorization(options: [.alert, .sound, .badge]) { ok, e in
                self.say("answer \(ok) \(e.map(String.init(describing:)) ?? "no error")")
                let n = UNMutableNotificationContent(); n.title = "PLAIN ALERT"; n.body = "From the tiny app"; n.sound = .default
                c.add(UNNotificationRequest(identifier: "one", content: n, trigger: UNTimeIntervalNotificationTrigger(timeInterval: 15, repeats: false))) { e in
                    self.say("set \(e.map(String.init(describing:)) ?? "no error")")
                    c.getPendingNotificationRequests { p in self.say("waiting \(p.count)") }
                }
            }
            func look() {
                c.getPendingNotificationRequests { p in c.getDeliveredNotifications { d in self.say("waiting \(p.count) shown \(d.count)") } }
                DispatchQueue.main.asyncAfter(deadline: .now() + 20) { look() }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 25) { look() }
        }
    }
}
