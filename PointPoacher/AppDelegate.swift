// Point Poacher iPhone app v1.1.4 - AppDelegate.swift
// v1.1.4: the app's window is made by SceneDelegate.swift now. An app built with Apple's iOS 27 tools that still makes its
// window here does not open at all (Apple's note TN3187), and from April 2027 Apple takes no build made with older ones.
import UIKit
import UserNotifications

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Set before this returns, or the phone has nobody to tell about the tap on an alert that opened the app.
        UNUserNotificationCenter.current().delegate = Alerts.shared
        return true
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken token: Data) {
        Alerts.shared.gotAddress(token)
    }
}
