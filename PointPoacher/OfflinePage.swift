// Point Poacher iPhone app v1.1.0 - OfflinePage.swift
// Opening with no signal. The phone keeps its own copy of the app page, saved once per opening after it has loaded, and
// shows that with the saved team; with nothing saved, a No connection page that tries again by itself when there is signal
// (Android savePageCopyOnce, showSavedPageOrOffline, showOfflinePage and watchForSignal).
import Foundation
import Network

final class OfflinePage {
    private let copy: URL = {
        let d = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        return d.appendingPathComponent("pp_page.html")
    }()
    private var kept = false
    private var watch: NWPathMonitor?
    private(set) var wifi = "Unknown"
    private(set) var tries = 0
    private var lastTry = ""

    /// Keeps this opening's copy of the page.
    func keep() {
        if kept { return }
        kept = true
        let to = copy
        URLSession.shared.dataTask(with: URLRequest(url: URL(string: APP_URL + "/")!, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30)) { d, r, _ in
            guard (r as? HTTPURLResponse)?.statusCode == 200, let d = d, d.count > 100_000, d.range(of: Data("_ppBuild".utf8)) != nil else { return }
            try? d.write(to: to, options: .atomic)
        }.resume()
    }

    var saved: String? {
        guard let s = try? String(contentsOf: copy, encoding: .utf8), s.count > 100_000 else { return nil }
        return s
    }

    /// Calls back on the main thread when the phone has a connection again, until stopped.
    func waitForSignal(_ back: @escaping () -> Void) {
        if watch != nil { return }
        let m = NWPathMonitor()
        watch = m
        m.pathUpdateHandler = { p in if p.status == .satisfied { DispatchQueue.main.async(execute: back) } }
        m.start(queue: .global(qos: .utility))
    }
    func stopWaiting() { watch?.cancel(); watch = nil }

    func tried() {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_GB"); f.dateFormat = "HH:mm"
        tries += 1
        lastTry = f.string(from: Date())
    }
    func opened() { tries = 0; stopWaiting() }

    func html(night: Bool) -> String {
        let bg = night ? "#0B1210" : "#AFBAC6", ink = night ? "#E9EEF5" : "#16202E", sub = night ? "#A9B6C6" : "#3C4A5A", edge = night ? "#2A3A52" : "#9DB0A6"
        let still = tries > 0 ? "<div id=\"st\">Still no connection. Last tried at \(lastTry).</div>" : ""
        return """
        <!DOCTYPE html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><style>
        @keyframes ppSp{to{transform:rotate(360deg)}}
        @keyframes ppIn{from{opacity:0;transform:translateY(6px)}to{opacity:1;transform:none}}
        @keyframes ppShake{0%,100%{transform:translateX(0)}20%{transform:translateX(-6px)}40%{transform:translateX(6px)}60%{transform:translateX(-4px)}80%{transform:translateX(3px)}}
        @keyframes ppPulse{0%,100%{transform:scale(1);opacity:1}50%{transform:scale(1.14);opacity:.7}}
        body{margin:0;min-height:100vh;display:flex;align-items:center;justify-content:center;background:\(bg);color:\(ink);padding:28px;box-sizing:border-box;font-family:-apple-system,sans-serif;text-align:center;-webkit-user-select:none}
        .c{border-radius:50%;display:flex;align-items:center;justify-content:center;box-sizing:border-box}
        #ic{width:132px;height:132px;margin:0 auto 22px;border:2px solid rgba(217,84,31,.18)}#ic.busy{animation:ppPulse 1s ease-in-out infinite}
        h1{font-size:22px;font-weight:800;margin:0 0 8px}p{font-size:14px;line-height:1.6;color:\(sub);margin:0 0 20px}
        #st{font-size:13px;font-weight:700;color:#D9541F;margin:0 0 14px;animation:ppIn .3s ease-out,ppShake .45s ease-in-out .3s}
        button{width:100%;min-height:52px;border-radius:12px;font-size:15px;font-weight:800;font-family:inherit;-webkit-tap-highlight-color:transparent}
        #rb{border:0;background:#D9541F;color:#fff;box-shadow:0 6px 18px rgba(217,84,31,.35);transition:transform .12s ease,background-color .12s ease}
        #rb:active,#rb.busy{transform:scale(.96);background:#B9441A}
        #rb .sp{display:inline-block;width:16px;height:16px;box-sizing:border-box;border:2.5px solid rgba(255,255,255,.35);border-top-color:#fff;border-radius:50%;animation:ppSp .8s linear infinite;vertical-align:-3px;margin-right:10px}
        #sb{margin-top:10px;background:transparent;border:1px solid \(edge);color:\(ink);font-size:14px}
        </style></head><body><div style="width:100%;max-width:340px">
        <div id="ic" class="c"><div class="c" style="width:98px;height:98px;border:2px solid rgba(217,84,31,.35)"><div class="c" style="width:66px;height:66px;background:#D9541F">
        <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M2 2l20 20"/><path d="M8.5 16.5a5 5 0 0 1 7 0"/><path d="M2 8.8a15 15 0 0 1 4.2-2.6"/><path d="M10.7 5.1A15 15 0 0 1 22 8.8"/><path d="M5 12.5a10 10 0 0 1 5.2-2.8"/><path d="M19 12.5a10 10 0 0 0-2.3-1.6"/></svg>
        </div></div></div><h1>No connection</h1>
        <p>There is no saved team on this phone yet, so Point Poacher needs a connection the first time. Your settings are kept.</p>
        \(still)<button id="rb">Try again now</button><button id="sb">Open phone settings</button>
        <div style="margin-top:14px;font-size:12px;color:\(sub)">It opens by itself as soon as there is signal.</div></div><script>
        function say(m){window.webkit.messageHandlers.pp.postMessage({m:m,a:[]})}
        var b=document.getElementById('rb');
        b.onclick=function(){if(b.disabled)return;b.disabled=true;b.className='busy';b.innerHTML='<span class="sp"></span>Trying again\\u2026';document.getElementById('ic').classList.add('busy');setTimeout(function(){say('retryOnline')},450)};
        document.getElementById('sb').onclick=function(){say('openSettings')};
        </script></body></html>
        """
    }
}
