// Point Poacher iPhone app v1.1.4 - SceneDelegate.swift
// The app's one window, which iOS asks for through the scene named in project.yml (UIApplicationSceneManifest).
import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let s = scene as? UIWindowScene else { return }
        // Opened by a tap on an alert: kept until the page is up (Alerts.deliver). iOS can make the window again later in the
        // app's life, and then the page that was up before is gone too.
        Alerts.shared.onOpen = nil
        if let r = options.notificationResponse { Alerts.shared.tapped(r) }
        let w = UIWindow(windowScene: s)
        w.backgroundColor = PP_BG
        w.rootViewController = AppViewController()
        w.makeKeyAndVisible()
        window = w
    }
}
