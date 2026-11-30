// Point Poacher iPhone app v1.0.0 - Store.swift
// The app's saved settings. Same names and same rules as the Android app's saved settings (MainActivity.kt),
// so the app page behaves the same on both phones:
//   "js_<key>"              the page's own saved data (NativeApp.setData / getData)
//   bearer_token, team_id,  the account the app opens with
//   saved_email
//   bearer_token_<email>,   each signed-in account's sign-in, team and renewal key
//   team_id_<email>, refresh_tok_<email>
//   previous_active_email   the account to go back to if a new sign-in is cancelled
import Foundation

final class Store {
    static let shared = Store()
    private let d: UserDefaults

    private init() {
        d = UserDefaults(suiteName: "pp.store") ?? .standard
    }

    // MARK: plain values
    func str(_ k: String) -> String { d.string(forKey: k) ?? "" }
    func int(_ k: String) -> Int { d.integer(forKey: k) }
    func bool(_ k: String) -> Bool { d.bool(forKey: k) }
    func set(_ k: String, _ v: String) { d.set(v, forKey: k) }
    func set(_ k: String, _ v: Int) { d.set(v, forKey: k) }
    func set(_ k: String, _ v: Bool) { d.set(v, forKey: k) }
    func remove(_ k: String) { d.removeObject(forKey: k) }
    var allKeys: [String] { Array(d.dictionaryRepresentation().keys) }
    func keys(withPrefix p: String) -> [String] { allKeys.filter { $0.hasPrefix(p) } }

    // MARK: the page's own data
    func pageData() -> [String: String] {
        var out: [String: String] = [:]
        for k in keys(withPrefix: "js_") {
            if let v = d.string(forKey: k) { out[String(k.dropFirst(3))] = v }
        }
        return out
    }
    func setPage(_ k: String, _ v: String) { d.set(v, forKey: "js_" + k) }
    func getPage(_ k: String) -> String { d.string(forKey: "js_" + k) ?? "" }
    func clearPage(_ k: String) { d.removeObject(forKey: "js_" + k) }

    // MARK: accounts list the page reads (js_fpl_accounts)
    func accounts() -> [[String: Any]] {
        let raw = getPage("fpl_accounts")
        guard let data = raw.data(using: .utf8),
              let arr = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { return [] }
        return arr
    }
    func saveAccounts(_ arr: [[String: Any]]) {
        if let data = try? JSONSerialization.data(withJSONObject: arr),
           let s = String(data: data, encoding: .utf8) { setPage("fpl_accounts", s) }
    }

    /// The stored spelling of an email, matched without regard to capitals (Android resolveStoredEmail).
    func resolveStoredEmail(_ email: String) -> String {
        let e = email.trimmingCharacters(in: .whitespaces)
        if e.isEmpty { return e }
        for k in keys(withPrefix: "bearer_token_") where !str(k).isEmpty {
            let stored = String(k.dropFirst("bearer_token_".count))
            if stored.caseInsensitiveCompare(e) == .orderedSame { return stored }
        }
        return e
    }

    func storedRefreshTok(_ email: String) -> String {
        let e = email.trimmingCharacters(in: .whitespaces)
        if e.isEmpty { return "" }
        let direct = str("refresh_tok_" + e)
        if !direct.isEmpty { return direct }
        for k in keys(withPrefix: "refresh_tok_") where !str(k).isEmpty {
            if String(k.dropFirst("refresh_tok_".count)).caseInsensitiveCompare(e) == .orderedSame { return str(k) }
        }
        return ""
    }

    func rowRefreshTok(_ email: String) -> String {
        let e = email.trimmingCharacters(in: .whitespaces)
        if e.isEmpty { return "" }
        for a in accounts() {
            if ((a["email"] as? String) ?? "").caseInsensitiveCompare(e) == .orderedSame {
                let t = (a["refreshToken"] as? String) ?? ""
                if !t.isEmpty { return t }
            }
        }
        return ""
    }

    /// Puts a new renewal key onto that account's row of the page's list (Android mergeRefreshTokenIntoAccounts).
    @discardableResult
    func mergeRefreshToken(email: String, tok: String) -> Bool {
        if email.isEmpty || tok.isEmpty { return false }
        var arr = accounts()
        var touched = false
        for i in arr.indices where ((arr[i]["email"] as? String) ?? "").caseInsensitiveCompare(email) == .orderedSame {
            arr[i]["refreshToken"] = tok
            touched = true
        }
        if touched { saveAccounts(arr) }
        return touched
    }

    /// Before the app page opens: every saved sign-in has a row in the page's list, and the active one is marked
    /// (Android showAppWebView backfill).
    func backfillAccounts(bearer: String) {
        var arr = accounts()
        var seen = Set(arr.compactMap { ($0["email"] as? String).flatMap { $0.isEmpty ? nil : $0 } })
        let active = str("saved_email")
        for k in keys(withPrefix: "bearer_token_") {
            let tok = str(k)
            let be = String(k.dropFirst("bearer_token_".count))
            if tok.isEmpty || be.isEmpty || seen.contains(be) { continue }
            let bt = int("team_id_" + be)
            if bt <= 0 { continue }
            arr.append(["email": be, "teamId": String(bt), "teamName": "Team \(bt)", "managerName": "",
                        "active": be == active, "session": "Bearer " + tok, "refreshToken": storedRefreshTok(be)])
            seen.insert(be)
        }
        if !active.isEmpty && !seen.contains(active) {
            let at = int("team_id")
            if at > 0 {
                arr.append(["email": active, "teamId": String(at), "teamName": "Team \(at)", "managerName": "",
                            "active": true, "session": "Bearer " + bearer, "refreshToken": storedRefreshTok(active)])
            }
        }
        for i in arr.indices { arr[i]["active"] = ((arr[i]["email"] as? String) ?? "") == active }
        saveAccounts(arr)
    }
}
