// Point Poacher iPhone app v1.0.0 - Accounts.swift
// What happens to the saved accounts on each sign-in, switch, renewal and sign-out. Each function is a line-by-line
// match of the Android app's own (MainActivity.kt, named beside each one), so both phones keep accounts the same way.
import Foundation

enum Accounts {
    static var s: Store { Store.shared }

    /// A new sign-in from the Premier League page (Android exchangeCodeForToken, the sign-in branch).
    /// Returns the sign-in to open the app with.
    static func completeSignIn(_ t: Auth.Tokens, _ me: Auth.Me?) -> String {
        let teamId = me?.entry ?? 0
        var email = s.str("saved_email")
        if email.isEmpty, let m = me, !m.email.isEmpty {
            email = m.email
            s.set("saved_email", email)
        }
        s.set("bearer_token", t.access)
        s.set("team_id", teamId)
        s.remove("previous_active_email")
        s.remove("reg_cancel_restores")
        if !email.isEmpty {
            s.set("bearer_token_" + email, t.access)
            s.set("team_id_" + email, teamId)
            if !t.refresh.isEmpty { s.set("refresh_tok_" + email, t.refresh) }
        }
        if !email.isEmpty && teamId > 0 {
            var arr = s.accounts()
            var seen = Set(arr.compactMap { ($0["email"] as? String).flatMap { $0.isEmpty ? nil : $0 } })
            for k in s.keys(withPrefix: "bearer_token_") {
                let tok = s.str(k)
                let be = String(k.dropFirst("bearer_token_".count))
                if tok.isEmpty || be.isEmpty || seen.contains(be) || be == email { continue }
                let bt = s.int("team_id_" + be)
                if bt <= 0 { continue }
                arr.append(["email": be, "teamId": String(bt), "teamName": "Team \(bt)", "managerName": "",
                            "active": false, "session": "Bearer " + tok, "refreshToken": s.storedRefreshTok(be)])
                seen.insert(be)
            }
            let found = arr.firstIndex { ($0["teamId"] as? String) == String(teamId) || ($0["email"] as? String) == email }
            var row: [String: Any] = found.map { arr[$0] } ?? [:]
            row["email"] = email
            row["teamId"] = String(teamId)
            if ((row["teamName"] as? String) ?? "").isEmpty { row["teamName"] = "Team \(teamId)" }
            if row["managerName"] == nil { row["managerName"] = "" }
            row["session"] = "Bearer " + t.access
            let oldTok = (row["refreshToken"] as? String) ?? ""
            row["refreshToken"] = !t.refresh.isEmpty ? t.refresh : (!oldTok.isEmpty ? oldTok : s.storedRefreshTok(email))
            for i in arr.indices { arr[i]["active"] = false }
            row["active"] = true
            if let f = found { arr[f] = row } else { arr.append(row) }
            s.saveAccounts(arr)
        }
        return t.access
    }

    /// Renews a sign-in with its saved renewal key, never a password (Android renewWithKey).
    /// Returns (true, new sign-in) or (false, the reason the page is told).
    static func renew(_ wantEmail: String) async -> (Bool, String) {
        var email = wantEmail.trimmingCharacters(in: .whitespaces)
        if !email.isEmpty { email = s.resolveStoredEmail(email) }
        if email.isEmpty { email = s.str("saved_email") }
        let key = s.rowRefreshTok(email).isEmpty ? s.storedRefreshTok(email) : s.rowRefreshTok(email)
        if key.isEmpty { return (false, "no_key") }
        let t: Auth.Tokens
        do { t = try await Auth.renew(key: key) }
        catch Auth.AuthError.refused(let why) { return (false, "key_refused:" + why) }
        catch { return (false, "error") }
        let me = await Auth.me(t.access)
        let ownerEmail = me?.email ?? ""
        let ownerEntry = me?.entry ?? 0
        if !email.isEmpty && !ownerEmail.isEmpty && ownerEmail.caseInsensitiveCompare(email) != .orderedSame {
            // another account's sign-in: filed under its real owner, reported as a failed renewal
            let ownerKey = s.resolveStoredEmail(ownerEmail)
            s.set("bearer_token_" + ownerKey, t.access)
            if ownerEntry > 0 { s.set("team_id_" + ownerKey, ownerEntry) }
            if !t.refresh.isEmpty { s.set("refresh_tok_" + ownerKey, t.refresh); s.mergeRefreshToken(email: ownerKey, tok: t.refresh) }
            return (false, "wrong_account")
        }
        let ownerKey = !email.isEmpty ? email : s.resolveStoredEmail(ownerEmail)
        s.set("bearer_token", t.access)
        if !ownerKey.isEmpty {
            s.set("bearer_token_" + ownerKey, t.access)
            s.set("saved_email", ownerKey)
            if ownerEntry > 0 { s.set("team_id_" + ownerKey, ownerEntry) }
            if !t.refresh.isEmpty { s.set("refresh_tok_" + ownerKey, t.refresh) }
        }
        if ownerEntry > 0 { s.set("team_id", ownerEntry) }
        if !ownerKey.isEmpty && !t.refresh.isEmpty { s.mergeRefreshToken(email: ownerKey, tok: t.refresh) }
        return (true, t.access)
    }

    /// Keeps the account in use so a cancelled new sign-in can go back to it (Android addAccount).
    static func stashForAdd() {
        let em = s.str("saved_email"), tk = s.str("bearer_token"), tm = s.int("team_id")
        if !em.isEmpty {
            s.set("previous_active_email", em)
            if !tk.isEmpty { s.set("bearer_token_" + em, tk) }
            if tm > 0 { s.set("team_id_" + em, tm) }
        }
        clearActive()
    }

    static func clearActive() {
        for k in ["bearer_token", "team_id", "saved_email", "saved_password"] { s.remove(k) }
    }

    /// Back on a cancelled sign-in: the previous account's sign-in, or "" when there is none (Android restorePreviousAccount).
    static func restorePrevious() -> String {
        let pe = s.str("previous_active_email")
        if pe.isEmpty { return "" }
        let pt = s.str("bearer_token_" + pe)
        if pt.isEmpty { return "" }
        let tm = s.int("team_id_" + pe)
        s.set("bearer_token", pt)
        s.set("saved_email", pe)
        s.remove("previous_active_email")
        s.remove("reg_cancel_restores")
        if tm > 0 { s.set("team_id", tm) } else { s.remove("team_id") }
        return pt
    }

    /// Android switchAccount. Returns (sign-in, team) to open with, or nil when the sign-in page is needed.
    static func switchTo(_ email: String) -> (String, Int)? {
        let ce = s.str("saved_email"), ct = s.str("bearer_token"), cm = s.int("team_id")
        let cachedToken = s.str("bearer_token_" + email), cachedTeam = s.int("team_id_" + email)
        if !ce.isEmpty {
            if !ct.isEmpty { s.set("bearer_token_" + ce, ct) }
            if cm > 0 { s.set("team_id_" + ce, cm) }
        }
        s.set("saved_email", email)
        s.remove("saved_password")
        if !cachedToken.isEmpty && cachedTeam > 0 {
            s.set("bearer_token", cachedToken)
            s.set("team_id", cachedTeam)
            var arr = s.accounts()
            for i in arr.indices {
                arr[i]["active"] = ((arr[i]["email"] as? String) ?? "") == email || ((arr[i]["teamId"] as? String) ?? "") == String(cachedTeam)
            }
            s.saveAccounts(arr)
            return (cachedToken, cachedTeam)
        }
        s.remove("bearer_token")
        s.remove("team_id")
        return nil
    }

    /// Android setActiveSession.
    static func setActiveSession(bearer: String, email: String, teamId: Int) {
        let clean = bearer.hasPrefix("Bearer ") ? String(bearer.dropFirst(7)) : bearer
        let blank = clean.trimmingCharacters(in: .whitespaces).isEmpty
        s.set("saved_email", email)
        if blank { s.remove("bearer_token") } else { s.set("bearer_token", clean) }
        if teamId > 0 { s.set("team_id", teamId) } else { s.remove("team_id") }
        if !email.isEmpty {
            if blank { s.remove("bearer_token_" + email) } else { s.set("bearer_token_" + email, clean) }
            if teamId > 0 { s.set("team_id_" + email, teamId) }
        }
    }

    /// Android removeAccount.
    static func remove(_ email: String) {
        if !email.isEmpty {
            for p in ["bearer_token_", "team_id_", "saved_pass_", "refresh_tok_"] { s.remove(p + email) }
        }
        if s.str("saved_email") == email { clearActive() }
    }

    /// Android purgeAllAccounts.
    static func purgeAll() {
        for k in s.allKeys where k.hasPrefix("bearer_token") || k.hasPrefix("team_id") || k.hasPrefix("saved_pass_")
            || k.hasPrefix("refresh_tok_") || k == "saved_email" || k == "saved_password" || k == "js_fpl_accounts" {
            s.remove(k)
        }
    }

    /// Android rememberActiveAccount (Create New FPL Team keeps the account it is leaving).
    static func rememberActive() {
        let em = s.str("saved_email"), tk = s.str("bearer_token"), tm = s.int("team_id")
        if em.isEmpty || tk.isEmpty { return }
        s.set("previous_active_email", em)
        s.set("bearer_token_" + em, tk)
        s.set("reg_cancel_restores", true)
        if tm > 0 { s.set("team_id_" + em, tm) }
    }

    /// Android signOut.
    static func signOut() {
        for k in ["bearer_token", "team_id", "saved_email", "saved_password"] { s.remove(k) }
    }
}
