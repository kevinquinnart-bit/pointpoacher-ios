// Point Poacher iPhone app v1.0.0 - AppDelegate.swift
import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let w = UIWindow(frame: UIScreen.main.bounds)
        w.backgroundColor = PP_BG
        w.rootViewController = AppViewController()
        w.makeKeyAndVisible()
        window = w
        return true
    }
}
