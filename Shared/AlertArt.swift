// Point Poacher iPhone app v1.1.0 - AlertArt.swift
// The pictures an alert card needs: the event icons in the app, and the clubs' shirts and badges from the app's picture
// store, kept on the phone so an alert finds them there (Android fetch, fileFor and warm). Checked again once a day; a
// failed download keeps the copy already held. The app and its alert part share one folder when Apple's signing allows it.
import ImageIO
import UIKit

enum AlertArt {
    private static let store = "https://pub-51a508b5574545109aa0d5e2bc715021.r2.dev/"
    static let group = "group.com.pointpoacher.app"

    static let folder: URL = {
        let fm = FileManager.default
        let base = fm.containerURL(forSecurityApplicationGroupIdentifier: group) ?? fm.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        let d = base.appendingPathComponent("pp_art")
        try? fm.createDirectory(at: d, withIntermediateDirectories: true)
        return d
    }()

    static func icon(_ k: String) -> UIImage? {
        guard let u = Bundle.main.url(forResource: "ic_" + k, withExtension: "png") else { return nil }
        return UIImage(contentsOfFile: u.path)
    }
    static func crest(_ short: String) -> UIImage? { short.isEmpty ? nil : picture("crests/\(short).png", 240) }
    static func kit(_ code: String, keeper: Bool) -> UIImage? {
        let k = code.isEmpty ? "GEN" : code
        if keeper && k != "GEN", let i = picture("\(k)_GK.png", 320) { return i }
        return picture("\(k).png", 320) ?? picture("GEN.png", 320)
    }

    /// Read no larger than it will be drawn, so the alert part stays inside the little memory it is given.
    private static func picture(_ path: String, _ most: Int) -> UIImage? {
        guard let f = file(path), let src = CGImageSourceCreateWithURL(f as CFURL, nil) else { return nil }
        let opts = [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceThumbnailMaxPixelSize: most,
                    kCGImageSourceCreateThumbnailWithTransform: true] as CFDictionary
        return CGImageSourceCreateThumbnailAtIndex(src, 0, opts).map { UIImage(cgImage: $0) }
    }

    /// The picture's file on the phone, downloaded or checked again when over a day old. Waits, so never on the main thread.
    private static func file(_ path: String) -> URL? {
        let f = folder.appendingPathComponent(path.replacingOccurrences(of: "/", with: "_"))
        let fm = FileManager.default
        let at = (try? fm.attributesOfItem(atPath: f.path))?[.modificationDate] as? Date
        if let at = at, Date().timeIntervalSince(at) < 86400 { return f }
        if Thread.isMainThread { return at == nil ? nil : f }
        var r = URLRequest(url: URL(string: store + path)!, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 6)
        if let at = at {
            let d = DateFormatter()
            d.locale = Locale(identifier: "en_US_POSIX"); d.timeZone = TimeZone(identifier: "GMT"); d.dateFormat = "EEE, dd MMM yyyy HH:mm:ss 'GMT'"
            r.setValue(d.string(from: at), forHTTPHeaderField: "If-Modified-Since")
        }
        let wait = DispatchSemaphore(value: 0)
        URLSession.shared.dataTask(with: r) { data, resp, _ in
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            if code == 200, let data = data, !data.isEmpty { try? data.write(to: f, options: .atomic) }
            if code == 304 { try? fm.setAttributes([.modificationDate: Date()], ofItemAtPath: f.path) }
            wait.signal()
        }.resume()
        _ = wait.wait(timeout: .now() + 7)
        return fm.fileExists(atPath: f.path) ? f : nil
    }

    private static var warmed = Date.distantPast
    /// Every club's shirt, keeper's shirt and badge, fetched while the app is open. At most every six hours.
    static func warm(_ clubs: [String]) {
        if Date().timeIntervalSince(warmed) < 6 * 3600 { return }
        warmed = Date()
        let codes = Set(clubs.map { $0.trimmingCharacters(in: .whitespaces).uppercased() }
            .filter { $0.range(of: "^[A-Z]{2,4}$", options: .regularExpression) != nil }).sorted()
        DispatchQueue.global(qos: .utility).async {
            _ = file("GEN.png")
            for k in codes { _ = file("\(k).png"); _ = file("\(k)_GK.png"); _ = file("crests/\(k).png") }
        }
    }
}
