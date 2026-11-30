// Point Poacher iPhone app v1.0.0 - Auth.swift
// Signing in with the Premier League's own sign-in page, the same way the Android app does (MainActivity.kt
// beginRegistrationAuth / exchangeCodeForToken / renewWithKey). The app never sees a password: the Premier League
// page hands back a one-time code, which is swapped here for a sign-in and a renewal key.
import Foundation
import CryptoKit

enum Auth {
    static let authBase = "https://account.premierleague.com/"
    static let clientId = "bfcbaf69-aade-4c1b-8f00-c1cb8a193030"
    static let redirectUri = "https://fantasy.premierleague.com/"
    static let ua = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"

    struct Pkce { let verifier: String; let challenge: String }

    static func b64url(_ data: Data) -> String {
        data.base64EncodedString().replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: "")
    }

    static func makePkce() -> Pkce {
        var bytes = [UInt8](repeating: 0, count: 32)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        let verifier = b64url(Data(bytes))
        let challenge = b64url(Data(SHA256.hash(data: Data(verifier.utf8))))
        return Pkce(verifier: verifier, challenge: challenge)
    }

    static func q(_ s: String) -> String {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        return s.addingPercentEncoding(withAllowedCharacters: allowed) ?? s
    }

    /// signIn true opens the sign-in page; false opens the create-an-account page (Android v1.79 / v1.17).
    static func authorizeUrl(_ p: Pkce, signIn: Bool) -> URL {
        let state = UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()
        var s = authBase + "as/authorize?client_id=\(clientId)&redirect_uri=\(q(redirectUri))&response_type=code" +
            "&scope=openid+profile+email+offline_access&state=\(state)&code_challenge=\(q(p.challenge))" +
            "&code_challenge_method=S256"
        if !signIn { s += "&action=registration" }
        return URL(string: s)!
    }

    struct Tokens { let access: String; let refresh: String }
    struct Me { let email: String; let entry: Int }
    enum AuthError: Error { case refused(String), network(String) }

    private static func post(_ body: String, timeout: TimeInterval = 8) async throws -> (Int, [String: Any]) {
        var r = URLRequest(url: URL(string: authBase + "as/token")!, timeoutInterval: timeout)
        r.httpMethod = "POST"
        r.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        r.setValue(ua, forHTTPHeaderField: "User-Agent")
        r.setValue("https://fantasy.premierleague.com/", forHTTPHeaderField: "Referer")
        r.setValue("https://fantasy.premierleague.com", forHTTPHeaderField: "Origin")
        r.setValue("application/json", forHTTPHeaderField: "Accept")
        r.httpBody = body.data(using: .utf8)
        let (data, resp) = try await URLSession.shared.data(for: r)
        let status = (resp as? HTTPURLResponse)?.statusCode ?? 0
        let json = (try? JSONSerialization.jsonObject(with: data) as? [String: Any]) ?? [:]
        return (status, json)
    }

    static func exchange(code: String, verifier: String) async throws -> Tokens {
        let body = "grant_type=authorization_code&code=\(q(code))&redirect_uri=\(q(redirectUri))" +
            "&code_verifier=\(q(verifier))&client_id=\(clientId)"
        let (status, j) = try await post(body)
        guard let access = j["access_token"] as? String, !access.isEmpty else {
            throw AuthError.refused((j["error"] as? String) ?? String(status))
        }
        return Tokens(access: access, refresh: (j["refresh_token"] as? String) ?? "")
    }

    static func renew(key: String) async throws -> Tokens {
        let body = "grant_type=refresh_token&refresh_token=\(q(key))&client_id=\(clientId)"
        let (status, j) = try await post(body)
        guard let access = j["access_token"] as? String, !access.isEmpty else {
            let why = (j["error"] as? String) ?? ""
            throw AuthError.refused(why.isEmpty ? String(status) : why)
        }
        return Tokens(access: access, refresh: (j["refresh_token"] as? String) ?? "")
    }

    /// Whose sign-in is it? FPL's own me/ is the only answer (Android v1.56). Nil when it can't be reached.
    static func me(_ access: String) async -> Me? {
        var r = URLRequest(url: URL(string: "https://fantasy.premierleague.com/api/me/")!, timeoutInterval: 8)
        r.setValue("Bearer " + access, forHTTPHeaderField: "Authorization")
        r.setValue("Bearer " + access, forHTTPHeaderField: "X-API-Authorization")
        r.setValue(ua, forHTTPHeaderField: "User-Agent")
        r.setValue("https://fantasy.premierleague.com/", forHTTPHeaderField: "Referer")
        guard let (data, _) = try? await URLSession.shared.data(for: r),
              let j = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let p = j["player"] as? [String: Any] else { return nil }
        return Me(email: (p["email"] as? String) ?? "", entry: (p["entry"] as? Int) ?? 0)
    }
}
