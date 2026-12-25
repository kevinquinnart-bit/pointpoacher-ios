// Point Poacher iPhone app v1.1.0 - AlertCard.swift
// The alert cards, drawn as the Android app draws them (PpAlertCard in MainActivity.kt), from the "art" the server sends
// with an alert: a player's card with his sticker, kick-off and full-time cards, both line-ups, the board and picture
// boards, and the deadline reminder. A card is 1000 wide and 460 to 740 high. thumb is the part of it an iPhone shows beside
// the alert before it is opened.
import UIKit

/// What came with an alert, read the way the server writes it: numbers may be words and words may be numbers.
struct Art {
    let o: [String: Any]
    init(_ o: [String: Any]) { self.o = o }
    init?(json: String) {
        guard let d = json.data(using: .utf8), let j = try? JSONSerialization.jsonObject(with: d) as? [String: Any] else { return nil }
        o = j
    }
    static func words(_ v: Any?) -> String {
        if let s = v as? String { return s }
        if let n = v as? NSNumber { return n.stringValue }
        return ""
    }
    static func number(_ v: Any?) -> Double { (v as? NSNumber)?.doubleValue ?? Double(words(v)) ?? 0 }
    func s(_ k: String, _ d: String = "") -> String { o[k] == nil ? d : Art.words(o[k]) }
    func i(_ k: String) -> Int { Int(Art.number(o[k])) }
    func list(_ k: String) -> [Any] { o[k] as? [Any] ?? [] }
    func rows(_ k: String) -> [[Any]] { list(k).compactMap { $0 as? [Any] } }
}

private extension Array where Element == Any {
    func s(_ i: Int) -> String { i < count ? Art.words(self[i]) : "" }
    func n(_ i: Int) -> Int { i < count ? Int(Art.number(self[i])) : 0 }
    func d(_ i: Int) -> CGFloat { i < count ? CGFloat(Art.number(self[i])) : 0 }
}

struct AlertCard {
    let picture: UIImage
    /// The part shown beside the alert, in card units.
    let thumb: CGRect

    private static let W: CGFloat = 1000
    private static let orange: UInt32 = 0xFFD9_541F, lime: UInt32 = 0xFFC6_F135, navy: UInt32 = 0xFF0C_1F33
    private static let white: UInt32 = 0xFFFF_FFFF, pale: UInt32 = 0xFFF0_F4F8, soft: UInt32 = 0xFF8A_9BB3, line: UInt32 = 0xFFDB_E4EF
    private static let cream: UInt32 = 0xFFF6_F0E2
    private static let green: UInt32 = 0xFF00_E676, red: UInt32 = 0xFFEF_4444, amber: UInt32 = 0xFFF5_9E0B

    private static func tone(_ k: String) -> UInt32 { k == "g" ? green : (k == "r" ? red : (k == "o" ? amber : pale)) }

    /// The dark card every alert is drawn on, with its accent edge.
    private static func panel(_ h: CGFloat, _ accent: UInt32, _ f: (Sheet) -> Void) -> UIImage {
        Sheet.draw(W, h) { c in
            let box = CGRect(x: 0, y: 0, width: W, height: h)
            c.fade(box, 0xFF1B_263B, 0xFF0D_1B2A, corner: 36)
            c.within(UIBezierPath(roundedRect: box, cornerRadius: 36)) { c.fill(CGRect(x: 0, y: 0, width: 14, height: h), accent) }
            c.roundEdge(box.insetBy(dx: 1, dy: 1), 35, 0x26FF_FFFF, 2)
            f(c)
        }
    }

    private static func headInk(_ c: UInt32) -> Ink { Ink(size: 30, color: c, heavy: true, spacing: 0.08) }

    // MARK: which card

    static func build(_ a: Art) -> AlertCard? {
        switch a.s("t") {
        case "board": return board(a)
        case "ko", "ft":
            let h = AlertArt.crest(a.s("h")), w = AlertArt.crest(a.s("a"))
            if a.s("t") == "ko", !(a.s("hx").isEmpty && a.s("ax").isEmpty) { return lineups(a, h, w) }
            return match(a, h, w)
        default: return player(a)
        }
    }

    /// The line under the title.
    static func words(_ a: Art) -> String {
        if !a.s("ln").isEmpty { return a.s("ln") }
        switch a.s("t") {
        case "pts": return a.s("l2").isEmpty ? a.s("l1") : a.s("l2")
        case "ko", "ft": return a.s("pl").isEmpty ? "" : "Your players: " + a.s("pl")
        case "board": return a.s("sub")
        default: return [a.s("l1"), a.s("l2")].filter { !$0.isEmpty }.joined(separator: " \u{00B7} ")
        }
    }

    // MARK: the sticker

    /// The player's sticker: silver frame, striped pitch, his shirt with its number, his name above and his club below.
    static func sticker(_ kit: UIImage?, _ name: String, _ club: String, number: String = "", ink nc: String = "") -> UIImage {
        let w: CGFloat = 288, h: CGFloat = 360
        return Sheet.draw(w, h) { c in
            let r = w * 0.105
            c.fade(CGRect(x: 0, y: 0, width: w, height: h), 0xFFFE_FEFE, 0xFFD9_DDE3, corner: r, slanted: true)
            let ins = w * 0.03
            let inner = CGRect(x: 0, y: 0, width: w, height: h).insetBy(dx: ins, dy: ins)
            c.within(UIBezierPath(roundedRect: inner, cornerRadius: max(2, r - ins))) {
                let sw = w * 0.115
                var x = inner.minX, i = 0
                while x < inner.maxX {
                    c.fill(ppBox(x, inner.minY, min(x + sw, inner.maxX), inner.maxY), i % 2 == 0 ? 0xFF3F_9D4F : 0xFF36_8F45)
                    x += sw; i += 1
                }
                let mid = CGPoint(x: inner.midX, y: inner.minY + inner.height * 0.28)
                if let gr = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                       colors: [ppColor(0x1AFF_FFFF).cgColor, ppColor(0x3800_0000).cgColor] as CFArray, locations: [0, 1]) {
                    c.g.drawRadialGradient(gr, startCenter: mid, startRadius: 0, endCenter: mid,
                                           endRadius: hypot(inner.width / 2, inner.maxY - mid.y), options: .drawsAfterEndLocation)
                }
                if let kit = kit {
                    let bw = inner.width * 0.76, bh = inner.height * 0.64
                    let box = CGRect(x: inner.midX - bw / 2, y: inner.midY - bh / 2, width: bw, height: bh)
                    c.contain(kit, box, shadow: 0x7300_0000, blur: w * 0.05, down: w * 0.03)
                    if !number.isEmpty && number.count <= 2 { shirtNumber(c, number, nc, box) }
                }
                let top = h * 0.15
                c.fill(ppBox(inner.minX, inner.minY, inner.maxX, inner.minY + top), navy)
                let nameInk = Ink(size: w * 0.072, color: lime, heavy: true, spacing: 0.05)
                c.centred(nameInk.fit(name.uppercased(), inner.width * 0.74), inner.midX, inner.minY + top / 2, nameInk)
                let dot = top * 0.42
                c.disc(inner.maxX - w * 0.058 - dot / 2, inner.minY + top / 2, dot / 2, orange)
                let foot = h * 0.14
                c.fill(ppBox(inner.minX, inner.maxY - foot, inner.maxX, inner.maxY), navy)
                c.fill(ppBox(inner.minX, inner.maxY - foot, inner.maxX, inner.maxY - foot + max(2, h * 0.015)), lime)
                let clubInk = Ink(size: w * 0.088, color: cream, heavy: true, spacing: 0.11)
                c.centred(clubInk.fit(club, inner.width * 0.92), inner.midX, inner.maxY - foot / 2 + h * 0.006, clubInk)
            }
        }
    }

    /// The shirt number, in the middle of the chest by its drawn shape. nc is the club's own ink, or "box:" and the colour of
    /// a plate behind a white number, for striped shirts.
    private static func shirtNumber(_ c: Sheet, _ no: String, _ nc: String, _ box: CGRect) {
        var k = Ink(size: box.height * 0.34, heavy: true)
        let most = box.width * 0.30, wide = k.width(no)
        if wide > most { k.size = k.size * most / wide }
        let plate = nc.hasPrefix("box:") ? ppHex(String(nc.dropFirst(4)), 0) : 0
        k.color = plate != 0 ? white : ppHex(nc, white)
        let lum = (0.299 * Double((k.color >> 16) & 0xFF) + 0.587 * Double((k.color >> 8) & 0xFF) + 0.114 * Double(k.color & 0xFF)) / 255
        let shape = CTLineGetBoundsWithOptions(k.line(no), .useGlyphPathBounds)
        let x = box.midX, y = box.minY + box.height * 0.505
        if plate != 0 {
            let dh = shape.height, pw = max(shape.width + dh * 0.40, dh * 1.10), ph = dh * 1.40
            c.round(CGRect(x: x - pw / 2, y: y - ph / 2, width: pw, height: ph), dh * 0.14, plate)
        }
        let at = CGPoint(x: x - shape.midX, y: y + shape.midY)
        // its edge, dark round a light figure and light round a dark one
        let edge: UInt32 = lum < 0.5 ? 0xD9FF_FFFF : 0xE60C_1F33, room = k.size * (lum < 0.5 ? 0.04 : 0.065)
        if plate == 0 {
            for t in stride(from: 0.0, to: 2 * Double.pi, by: Double.pi / 8) {
                c.text(no, at.x + CGFloat(cos(t)) * room, at.y + CGFloat(sin(t)) * room, k.colored(edge | 0xFF00_0000))
            }
        }
        c.text(no, at.x, at.y, k)
    }

    private static func badge(_ c: Sheet, _ b: UIImage?, _ short: String, _ box: CGRect) {
        if let b = b { c.contain(b, box); return }
        c.disc(box.midX, box.midY, min(box.width, box.height) / 2, 0xFF26_354D)
        c.centred(short, box.midX, box.midY, Ink(size: box.height * 0.28, color: pale))
    }

    /// The event icons from x, then where the words after them start.
    private static func icons(_ c: Sheet, _ a: Art, _ x0: CGFloat, _ top: CGFloat, _ size: CGFloat, _ step: CGFloat, _ most: Int) -> CGFloat {
        var x = x0
        for k in a.list("ic").prefix(most) {
            guard let i = AlertArt.icon(Art.words(k)) else { continue }
            c.picture(i, CGRect(x: x, y: top, width: size, height: size))
            x += step
        }
        return x
    }

    /// The heading in the event's colour, or in an orange pill for a test alert.
    private static func heading(_ c: Sheet, _ a: Art, _ x: CGFloat, _ accent: UInt32) {
        let hd = a.s("hd")
        if hd.isEmpty { return }
        if a.i("x") == 1 { pill(c, hd, x, 76) } else { c.level(hd, x, 76, headInk(accent)) }
    }
    @discardableResult
    private static func pill(_ c: Sheet, _ t: String, _ x: CGFloat, _ y: CGFloat) -> CGFloat {
        let k = headInk(white), w = k.width(t)
        c.round(CGRect(x: x, y: y - 20, width: w + 36, height: 40), 20, orange)
        c.centred(t, x + (w + 36) / 2, y, k)
        return w + 36
    }

    private static func teams(_ a: Art) -> [String] {
        a.s("tm").components(separatedBy: ", ").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }
    private static func teamLine(_ a: Art) -> String {
        a.s("tm").isEmpty ? "" : (a.s("tm").contains(", ") ? "In teams: " : "In team: ") + a.s("tm")
    }

    // MARK: a player's alert

    private static func player(_ a: Art) -> AlertCard {
        let keeper = a.i("pos") == 1
        let st = sticker(AlertArt.kit(a.s("kit"), keeper: keeper), a.s("nm"), a.s("cn").isEmpty ? a.s("cs") : a.s("cn"),
                         number: a.s("no"), ink: keeper ? "" : a.s("nc"))
        let crest = AlertArt.crest(a.s("cs"))
        let x0: CGFloat = 374, right: CGFloat = 956, room = right - x0
        let tms = teams(a), bd = a.s("t") == "pts" ? a.rows("bd") : []
        let l1Ink = Ink(size: 36, color: line), l2Ink = Ink(semi: false, size: 30, color: soft)
        let l1 = a.s("l1").isEmpty ? [] : (a.s("t") == "news" ? l1Ink.wrap(a.s("l1"), room, 2) : [a.s("l1")])
        let l2 = a.s("l2").isEmpty ? [] : l2Ink.wrap(a.s("l2"), room, 2)

        // As tall as its lines need, with the lines a little closer when there are many
        var bs: CGFloat = 50, ts: CGFloat = 42, h: CGFloat = 500
        if bd.isEmpty {
            for s: CGFloat in [42, 38, 34] {
                ts = s
                h = 232 + CGFloat(l1.count) * 46 + (l1.isEmpty ? 0 : 2) + CGFloat(l2.count) * 40 + (a.s("pt").isEmpty ? 0 : 46)
                    + (tms.isEmpty ? 0 : 52 + CGFloat(tms.count) * s) + 32
                if h <= 740 { break }
            }
        } else {
            for (b, s) in [(50, 42), (44, 38), (40, 34)] as [(CGFloat, CGFloat)] {
                bs = b; ts = s
                h = 288 + CGFloat(bd.count) * b + 50 + (tms.isEmpty ? 0 : 40 + CGFloat(tms.count) * s) + 34
                if h <= 740 { break }
            }
        }
        h = min(740, max(500, h))
        let accent = ppHex(a.s("ac"), 0xFF00_C853)

        let image = panel(h, accent) { c in
            heading(c, a, icons(c, a, x0, 44, 64, 74, 5) + 8, accent)
            c.contain(st, ppBox(46, 70, 334, 430), shadow: 0x6600_0000, blur: 28, down: 8)
            if let b = crest { c.contain(b, ppBox(836, 40, 956, 160), shadow: 0x78FF_FFFF, blur: 18) }
            let topRight: CGFloat = crest != nil ? 812 : 956
            let name = a.s("nm").uppercased()
            let nk = Ink(size: 58, heavy: true).shrunk(name, topRight - x0, down: 38)
            let shown = nk.fit(name, topRight - x0)
            c.text(shown, x0, 178, nk)
            let club = Ink(semi: false, size: 32, color: soft), after = x0 + nk.width(shown) + 14
            if !a.s("cs").isEmpty, after + club.width(a.s("cs")) <= topRight { c.text(a.s("cs"), after, 178, club) }
            var y: CGFloat = 232
            for s in l1 { c.text(l1Ink.fit(s, a.s("t") == "news" ? room : topRight - x0), x0, y, l1Ink); y += 46 }
            if !l1.isEmpty { y += 2 }

            func total(_ yy: CGFloat) {
                let k = Ink(size: 60, color: tone(a.s("pc")), heavy: true)
                c.text(k.fit(a.s("pt"), room), x0, yy, k)
            }
            func inTeams() {
                c.text(tms.count > 1 ? "IN TEAMS" : "IN TEAM", x0, y, Ink(size: 26, color: soft, spacing: 0.1))
                let k = Ink(size: 34, color: pale)
                for t in tms { y += ts; if y > h - 14 { break }; c.text(k.fit(t, room), x0, y, k) }
            }
            if !bd.isEmpty {
                y = 288
                for r in bd {
                    let v = r.n(1), s = (v > 0 ? "+" : (v < 0 ? "-" : "")) + String(abs(v))
                    let pk = Ink(size: 36, color: v > 0 ? green : (v < 0 ? red : soft), heavy: true), pw = pk.width(s)
                    c.text(s, right - pw, y, pk)
                    let wk = Ink(semi: false, size: 36, color: line)
                    c.text(wk.fit(r.s(0), room - pw - 24), x0, y, wk)
                    y += bs
                }
                if !a.s("pt").isEmpty { y += 20; total(y); y += 30 }
                if !tms.isEmpty { y += 10; inTeams() }
                return
            }
            for s in l2 { c.text(s, x0, y, l2Ink); y += 40 }
            if !a.s("pt").isEmpty { y += 46; total(y) }
            if !tms.isEmpty { y += 52; inTeams() }
        }
        return AlertCard(picture: image, thumb: ppBox(46, 70, 334, 430).insetBy(dx: -36, dy: 0))
    }

    // MARK: kick-off and full time

    private static func match(_ a: Art, _ home: UIImage?, _ away: UIImage?) -> AlertCard {
        let hp = a.list("hp"), ap = a.list("ap"), n = max(hp.count, ap.count)
        let step: CGFloat = n <= 9 ? 40 : 34, foot = teamLine(a), l2 = a.s("l2")
        let h: CGFloat = n > 0 ? min(740, max(500, 318 + CGFloat(n) * step + 8 + (l2.isEmpty ? 0 : 40) + (foot.isEmpty ? 0 : 46) + 24)) : 500
        let accent = ppHex(a.s("ac"), 0xFF00_C853)
        let image = panel(h, accent) { c in
            heading(c, a, icons(c, a, 50, 44, 64, 74, 5) + 8, accent)
            badge(c, home, a.s("h"), ppBox(225, 112, 355, 242))
            badge(c, away, a.s("a"), ppBox(645, 112, 775, 242))
            let ck = Ink(size: 28, color: pale)
            c.centred(ck.fit(a.s("hn", a.s("h")), 220), 290, 268, ck)
            c.centred(ck.fit(a.s("an", a.s("a")), 220), 710, 268, ck)
            if a.s("hs").isEmpty && a.s("as").isEmpty { c.centred("v", 500, 177, Ink(size: 84, color: soft)) } else {
                c.centred(a.s("hs") + " - " + a.s("as"), 500, 177, Ink(size: 88, heavy: true))
            }
            func mid(_ s: String, _ y: CGFloat, _ k: Ink) { let t = k.fit(s, W - 100); c.text(t, W / 2 - k.width(t) / 2, y, k) }
            let tight = !l2.isEmpty
            var y: CGFloat = tight ? 306 : 312
            if n > 0 {
                let k = Ink(size: n <= 9 ? 32 : 28, color: pale, heavy: true)
                var yy: CGFloat = 318
                for i in 0..<n {
                    for (list, x) in [(hp, 290), (ap, 710)] as [([Any], CGFloat)] where i < list.count {
                        let s = k.fit(Art.words(list[i]), 380)
                        c.text(s, x - k.width(s) / 2, yy, k)
                    }
                    yy += step
                }
                y = yy + 8
            } else if !a.s("pl").isEmpty {
                mid("YOUR PLAYERS", y, Ink(size: 22, color: soft, spacing: 0.1))
                var k = Ink(size: 36, color: pale, heavy: true), lines: [String] = []
                for s: CGFloat in tight ? [32, 30, 28] : [36, 32, 28] {
                    k.size = s
                    lines = k.wrap(a.s("pl"), W - 100, 2)
                    if !lines.contains(where: { $0.hasSuffix("\u{2026}") }) { break }
                }
                y += tight ? 34 : 42
                for s in lines { mid(s, y, k); y += k.size + (tight ? 6 : 8) }
                y += 2
            }
            if !l2.isEmpty { mid(l2, y, Ink(semi: false, size: 28, color: soft)); y += 40 }
            if !foot.isEmpty { mid(foot, y, Ink(semi: false, size: 36, color: soft, slant: 0.2).shrunk(foot, W - 100, down: 28, by: 4)) }
        }
        return AlertCard(picture: image, thumb: ppBox(300, 84, 700, 270))
    }

    // MARK: both line-ups

    private struct Man { let pos: Int, mine: Bool, name: String }

    private static func lineups(_ a: Art, _ home: UIImage?, _ away: UIImage?) -> AlertCard {
        func eleven(_ s: String) -> [Man] {
            s.split(separator: "|").map { e in
                var r = String(e)
                let p = Int(r.prefix(1))
                if p != nil { r.removeFirst() }
                let m = r.hasPrefix("*")
                if m { r.removeFirst() }
                return Man(pos: p ?? 0, mine: m, name: r)
            }
        }
        func bench(_ s: String) -> [Man] {
            s.split(separator: "|").map { Man(pos: 0, mine: $0.hasPrefix("*"), name: $0.hasPrefix("*") ? String($0.dropFirst()) : String($0)) }
        }
        let xi = [eleven(a.s("hx")), eleven(a.s("ax"))], subs = [bench(a.s("hb")), bench(a.s("ab"))], out = [a.s("ho"), a.s("ao")]
        let foot = teamLine(a), sep = "  \u{00B7}  "
        let colL: [CGFloat] = [40, 504], colW: CGFloat = 456, gutter: CGFloat = 62, first: CGFloat = 150

        // Each position's names along a line, wrapping when it is full. The number is the position, or -1 when it goes on.
        func flow(_ rows: [Man], _ size: CGFloat) -> [(Int, [Man])] {
            let k = Ink(size: size), most = colW - gutter - 14, gap = k.width(sep + ".") - k.width(".")
            var lines: [(Int, [Man])] = [], cur: [Man] = [], w: CGFloat = 0
            func close() {
                if cur.isEmpty { return }
                lines.append((lines.last?.1.first?.pos == cur[0].pos ? -1 : cur[0].pos, cur))
                cur = []; w = 0
            }
            for r in rows {
                let rw = min(k.width(r.name), most)
                if let p = cur.last?.pos, p != r.pos || w + gap + rw > most { close() }
                w += (cur.isEmpty ? 0 : gap) + rw
                cur.append(r)
            }
            close()
            return lines
        }
        // The bench over at most this many lines, ending "+N" when they don't all fit
        func benchLines(_ b: [Man], _ size: CGFloat, _ most: Int) -> [[Man]] {
            let k = Ink(semi: false, size: size), room = colW - 28, gap = k.width(sep + ".") - k.width(".")
            func width(_ l: [Man]) -> CGFloat { l.reduce(0) { $0 + k.width($1.name) } + gap * CGFloat(max(0, l.count - 1)) }
            var lines: [[Man]] = [], cur: [Man] = []
            for (i, m) in b.enumerated() {
                if !cur.isEmpty && width(cur + [m]) > room {
                    lines.append(cur); cur = []
                    if lines.count == most {
                        var left = b.count - i
                        while lines[most - 1].count > 1 && width(lines[most - 1]) + gap + k.width("+\(left)") > room { lines[most - 1].removeLast(); left += 1 }
                        lines[most - 1].append(Man(pos: 0, mine: false, name: "+\(left)"))
                        return lines
                    }
                }
                cur.append(m)
            }
            if !cur.isEmpty { lines.append(cur) }
            return lines
        }
        func groups(_ l: [Man]) -> Int { var g = 0, last = -1; for m in l where m.pos != last { g += 1; last = m.pos }; return max(0, g - 1) }
        let gaps = CGFloat(max(groups(xi[0]), groups(xi[1])))
        let anySubs = !(subs[0].isEmpty && subs[1].isEmpty), anyOut = !(out[0].isEmpty && out[1].isEmpty)
        // name size, line step, gap between positions, bench size, bench step
        let sizes: [[CGFloat]] = [[50, 60, 8, 42, 50], [48, 58, 8, 40, 48], [46, 56, 7, 39, 47], [44, 54, 7, 38, 46], [42, 51, 6, 36, 44], [40, 49, 6, 34, 42],
                                  [38, 47, 5, 33, 40], [36, 45, 5, 31, 38], [34, 42, 4, 29, 36], [32, 40, 4, 28, 34], [30, 38, 4, 26, 33], [28, 36, 4, 24, 30],
                                  [26, 33, 3, 22, 28]]
        var z = sizes[sizes.count - 1], most = 1, showFoot = !foot.isEmpty, rows = 0, h: CGFloat = 0
        func total() -> CGFloat {
            rows = max(flow(xi[0], z[0]).count, flow(xi[1], z[0]).count)
            let b = anySubs ? max(benchLines(subs[0], z[3], most).count, benchLines(subs[1], z[3], most).count) : 0
            return first + CGFloat(rows) * z[1] + gaps * z[2] + (anySubs ? 40 + CGFloat(b) * z[4] : 0) + (anyOut ? 10 + z[4] : 0) + (showFoot ? 46 : 0) + 24
        }
        search: for s in sizes {
            z = s
            for m in [2, 1] { most = m; h = total(); if h <= 740 { break search } }
        }
        if h > 740 { showFoot = false; h = total() }
        h = min(740, max(500, h))
        let benchRows = anySubs ? max(benchLines(subs[0], z[3], most).count, benchLines(subs[1], z[3], most).count) : 0
        let accent = ppHex(a.s("ac"), 0xFF00_C853)

        let image = panel(h, accent) { c in
            let x = icons(c, a, 50, 26, 44, 54, 3)
            c.level(a.s("hd", "LINE-UPS"), x + 8, 48, headInk(accent))
            if !a.s("l2").isEmpty { let k = Ink(semi: false, size: 28, color: soft); c.level(a.s("l2"), W - 50 - k.width(a.s("l2")), 48, k) }
            c.fill(ppBox(499, 84, 501, h - (showFoot ? 78 : 26)), 0x22FF_FFFF)
            for side in 0...1 {
                let l = colL[side], mid = l + colW / 2
                let nk = Ink(size: 30, color: pale, heavy: true), short = side == 0 ? a.s("h") : a.s("a")
                let name = nk.fit(side == 0 ? a.s("hn", short) : a.s("an", short), colW - 94)
                let bx = mid - (70 + nk.width(name)) / 2
                badge(c, side == 0 ? home : away, short, CGRect(x: bx, y: 82, width: 52, height: 52))
                c.level(name, bx + 70, 108, nk)
                c.fill(ppBox(l + 14, 142, l + colW - 14, 144), 0x1FFF_FFFF)
                var top = first, begun = false
                for (p, men) in flow(xi[side], z[0]) {
                    if p != -1 {
                        if begun { top += z[2] }
                        begun = true
                        c.text(["", "GK", "DEF", "MID", "FWD"][min(4, max(0, p))], l + 16, top + z[1] * 0.70,
                               Ink(size: min(20, z[0] * 0.45), color: 0xFF6B_7C95, spacing: 0.08))
                    }
                    var xx = l + gutter
                    for (i, m) in men.enumerated() {
                        if i > 0 { let k = Ink(semi: false, size: z[0], color: 0xFF4B_5B73); c.text(sep, xx, top + z[1] * 0.72, k); xx += k.width(sep + ".") - k.width(".") }
                        let k = m.mine ? Ink(size: z[0], color: 0xFF4A_DE80, heavy: true)
                            : (m.pos == 0 ? Ink(semi: false, size: z[0], color: soft, slant: 0.2) : Ink(size: z[0], color: 0xFFE2_E8F0))
                        let t = k.fit(m.name, colW - gutter - 14)
                        c.text(t, xx, top + z[1] * 0.72, k); xx += k.width(t)
                    }
                    top += z[1]
                }
                var y = first + CGFloat(rows) * z[1] + gaps * z[2]
                if anySubs {
                    y += 12
                    c.text("SUBS", l + 16, y + 20, Ink(size: min(24, max(20, z[0] * 0.5)), color: 0xFF6B_7C95, spacing: 0.12))
                    y += 28
                    for men in benchLines(subs[side], z[3], most) {
                        var xx = l + 16
                        let by = y + z[4] * 0.74
                        for (i, m) in men.enumerated() {
                            if i > 0 { let k = Ink(semi: false, size: z[3], color: 0xFF4B_5B73); c.text(sep, xx, by, k); xx += k.width(sep + ".") - k.width(".") }
                            let k = Ink(semi: false, size: z[3], color: m.mine ? 0xFF4A_DE80 : 0xFFB8_C4D4, heavy: m.mine)
                            c.text(m.name, xx, by, k); xx += k.width(m.name)
                        }
                        y += z[4]
                    }
                    y = first + CGFloat(rows) * z[1] + gaps * z[2] + 40 + CGFloat(benchRows) * z[4]
                }
                if !out[side].isEmpty {
                    let k = Ink(size: z[3], color: 0xFFF8_7171, heavy: true)
                    c.text(k.fit("Not in squad: " + out[side], colW - 32), l + 16, y + 10 + z[4] * 0.74, k)
                }
            }
            if showFoot { let k = Ink(semi: false, size: 26, color: soft, slant: 0.2), t = k.fit(foot, W - 100); c.text(t, W / 2 - k.width(t) / 2, h - 34, k) }
        }
        return AlertCard(picture: image, thumb: ppBox(40, 76, 500, 76 + min(h - 100, 420)))
    }

    // MARK: the boards

    /// The icon, the heading, the big line and the line under it, as every board starts.
    private static func boardTop(_ c: Sheet, _ a: Art, _ x0: CGFloat, _ accent: UInt32, headTo: CGFloat, room: CGFloat) {
        icon(c, a.s("ico"), x0 + 30, 80, accent)
        let hk = headInk(accent)
        c.level(hk.fit(a.s("hd").uppercased(), headTo - x0 - 80), x0 + 80, 78, hk)
        let bk = Ink(size: 72, heavy: true).shrunk(a.s("big"), room, down: 42)
        c.text(bk.fit(a.s("big"), room), x0, 192, bk)
        if !a.s("sub").isEmpty {
            let sk = Ink(size: 36, color: line).shrunk(a.s("sub"), room, down: 28)
            c.text(sk.fit(a.s("sub"), room), x0, 250, sk)
        }
    }

    /// Rows of words on the left and a figure on the right, both smaller before either is cut.
    private static func boardRows(_ c: Sheet, _ rows: [[Any]], _ x0: CGFloat, _ h: CGFloat) {
        var y: CGFloat = 334
        let right = W - 60, room = right - x0
        for r in rows {
            if y > h - 20 { break }
            var fk = Ink(size: 34, color: tone(r.s(2)), heavy: true), wk = Ink(semi: false, size: 34, color: cream)
            while fk.size > 28 && fk.width(r.s(1)) + 24 + wk.width(r.s(0)) > room { fk.size -= 1; wk.size -= 1 }
            let most = max(room * 0.45, room - wk.width(r.s(0)) - 24), figure = fk.fit(r.s(1), most), fw = fk.width(figure)
            c.text(figure, right - fw, y, fk)
            c.text(wk.fit(r.s(0), room - fw - 24), x0, y, wk)
            c.fill(ppBox(x0, y + 18, right, y + 20), 0x1AFF_FFFF)
            y += 56
        }
    }

    private static func share(_ c: Sheet, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ w: CGFloat, _ part: CGFloat, _ accent: UInt32, _ big: String, _ unit: String) {
        c.ring(x, y, r, 0x26FF_FFFF, w)
        c.arc(x, y, r, max(0.04, min(1, part)), accent, w)
        c.centred(big, x, y - r * 0.1, Ink(size: r * 0.7, heavy: true))
        c.centred(unit, x, y + r * 0.45, Ink(size: r * 0.22, color: soft, spacing: 0.12))
    }

    private static func board(_ a: Art) -> AlertCard {
        switch a.s("pic") {
        case "subs" where !a.rows("sb").isEmpty: return subsBoard(a)
        case "rank" where !a.list("rk").isEmpty: return rankBoard(a)
        case "pred" where !a.rows("pr").isEmpty: return predictionBoard(a)
        default: break
        }
        let rows = Array(a.rows("rows").prefix(6)), rg = a.list("rg"), ring = rg.count >= 3
        let h = min(740, max(460, 334 + CGFloat(max(0, rows.count - 1)) * 56 + 46)), accent = ppHex(a.s("ac"), orange)
        let image = panel(h, accent) { c in
            boardTop(c, a, 60, accent, headTo: ring ? 720 : W - 50, room: ring ? 600 : W - 120)
            boardRows(c, rows, 60, h)
            if ring { share(c, 840, 175, 92, 16, rg.d(2), accent, rg.s(0), rg.s(1)) }
        }
        return AlertCard(picture: image, thumb: ring ? ppBox(728, 63, 952, 287) : ppBox(40, 30, 280, 270))
    }

    private static func arrow(_ c: Sheet, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat, up: Bool, _ fill: UInt32) {
        c.g.saveGState()
        c.g.setShadow(offset: CGSize(width: 0, height: 3), blur: 8, color: ppColor(0x6600_0000).cgColor)
        c.disc(x, y, r, fill)
        c.g.restoreGState()
        c.ring(x, y, r, white, 2.5)
        let h = r * 0.55, s: CGFloat = up ? 1 : -1
        c.shape([x, y - h * s, x + h, y + h * 0.6 * s, x - h, y + h * 0.6 * s], white)
    }

    private static func sideHeight(_ a: Art) -> CGFloat { min(740, max(470, 334 + CGFloat(max(0, min(6, a.rows("rows").count) - 1)) * 56 + 46)) }

    /// An automatic substitution: who came on, in front of who went off.
    private static func subsBoard(_ a: Art) -> AlertCard {
        let s = a.rows("sb")[0], h = sideHeight(a), accent = ppHex(a.s("ac"), orange)
        let on = sticker(AlertArt.kit(s.s(1), keeper: s.n(2) == 1), s.s(0), s.s(5), number: s.s(3), ink: s.s(4))
        let off = sticker(AlertArt.kit(s.s(7), keeper: s.n(8) == 1), s.s(6), s.s(11), number: s.s(9), ink: s.s(10))
        let image = panel(h, accent) { c in
            let back = ppBox(176, 40, 344, 250), front = ppBox(40, 150, 256, 420)
            c.picture(off, back)
            c.round(back, back.width * 0.105, 0x8C0D_1B2A)
            arrow(c, back.maxX - 14, back.minY + 14, 22, up: false, red)
            c.contain(on, front, shadow: 0x6600_0000, blur: 28, down: 8)
            arrow(c, front.minX + 14, front.minY + 14, 22, up: true, 0xFF16_A34A)
            boardTop(c, a, 374, accent, headTo: W - 50, room: W - 434)
            boardRows(c, Array(a.rows("rows").prefix(6)), 374, h)
        }
        return AlertCard(picture: image, thumb: ppBox(24, 120, 324, 420))
    }

    /// A league: the place, and how far it has moved.
    private static func rankBoard(_ a: Art) -> AlertCard {
        let rk = a.list("rk"), move = rk.n(1), of = rk.n(2), h = sideHeight(a), accent = ppHex(a.s("ac"), orange)
        let image = panel(h, accent) { c in
            let b = ppBox(46, 60, 334, 410)
            c.fade(b, 0xFF22_324D, 0xFF15_233A, corner: 30)
            c.roundEdge(b, 30, 0x33FF_FFFF, 2)
            c.centred("RANK", b.midX, 112, Ink(size: 28, color: soft, heavy: true, spacing: 0.14))
            let place = "#" + rk.s(0)
            c.centred(place, b.midX, 204, Ink(size: 150, heavy: true).shrunk(place, b.width - 40, down: 60, by: 4))
            if of > 0 { c.centred("of \(of)", b.midX, 298, Ink(semi: false, size: 28, color: soft)) }
            let tint = move > 0 ? green : (move < 0 ? red : soft), k = Ink(size: 34, color: tint, heavy: true)
            let t = move > 0 ? "UP \(move)" : (move < 0 ? "DOWN \(-move)" : "NO CHANGE"), y: CGFloat = 356
            let x = b.midX - (k.width(t) + (move != 0 ? 38 : 0)) / 2, s: CGFloat = move > 0 ? 1 : -1
            if move != 0 { c.shape([x + 13, y - 14.3 * s, x + 26, y + 10.4 * s, x, y + 10.4 * s], tint) }
            c.level(t, x + (move != 0 ? 38 : 0), y, k)
            boardTop(c, a, 374, accent, headTo: W - 50, room: W - 434)
            boardRows(c, Array(a.rows("rows").prefix(6)), 374, h)
        }
        return AlertCard(picture: image, thumb: ppBox(46, 80, 334, 390))
    }

    /// A prediction result: you, the app and the market, each with a bar to its points.
    private static func predictionBoard(_ a: Art) -> AlertCard {
        let pr = Array(a.rows("pr").prefix(6)), accent = ppHex(a.s("ac"), orange), step: CGFloat = 72
        let h = min(740, max(470, 296 + CGFloat(pr.count) * step + 26)), best = CGFloat(max(1, pr.map { $0.n(1) }.max() ?? 1))
        let image = panel(h, accent) { c in
            boardTop(c, a, 60, accent, headTo: W - 50, room: W - 120)
            for (i, r) in pr.enumerated() {
                let y = 296 + CGFloat(i) * step + step / 2, kind = r.s(3), top = r.n(4) == 1
                let tint: UInt32 = kind == "a" ? amber : (kind == "b" ? 0xFF8B_5CF6 : orange)
                if i % 2 == 0 { c.round(ppBox(40, y - step / 2 + 4, W - 40, y + step / 2 - 4), 16, 0x0DFF_FFFF) }
                c.round(ppBox(60, y - 22, 236, y + 22), 10, tint)
                c.centred(kind == "a" ? "APP" : (kind == "b" ? "MARKET" : "YOU"), 148, y,
                          Ink(size: 26, color: kind == "a" ? 0xFF1A_1200 : white, heavy: true, spacing: 0.08))
                let label = kind == "y" && r.s(0) != "You" ? r.s(0) : "", exact = r.n(2) > 0 ? "\(r.n(2)) exact" : ""
                if label.isEmpty { c.level(exact, 256, y, Ink(semi: false, size: 30, color: soft)) } else {
                    let k = Ink(semi: false, size: 30, color: cream)
                    c.text(k.fit(label, 264), 256, y - 4, k)
                    c.text(exact, 256, y + 26, Ink(semi: false, size: 24, color: soft))
                }
                c.round(ppBox(540, y - 9, 740, y + 9), 9, 0x1FFF_FFFF)
                c.round(ppBox(540, y - 9, 540 + max(18, 200 * min(1, CGFloat(r.n(1)) / best)), y + 9), 9, tint)
                let k = Ink(size: 38, color: top ? 0xFFF9_C74F : white, heavy: true), t = "\(r.n(1)) PTS"
                c.level(t, W - 60 - k.width(t), y, k)
                if top { c.scaled(0.62, 772, y) { icon(c, "trophy", 772, y + 2, 0xFFF9_C74F) } }
            }
        }
        return AlertCard(picture: image, thumb: ppBox(40, 30, 340, 330))
    }

    /// The boards' icons, drawn as lines, centred on (x, y).
    private static func icon(_ c: Sheet, _ k: String, _ x: CGFloat, _ y: CGFloat, _ t: UInt32) {
        func l(_ p: CGFloat...) { c.lines(stride(from: 0, to: p.count, by: 2).flatMap { [x + p[$0], y + p[$0 + 1]] }, t, 6) }
        switch k {
        case "clock":
            c.ring(x, y, 24, t, 6)
            l(0, 0, 0, -16); l(0, 0, 12, 6); l(-6, -32, 6, -32)
        case "chart":
            l(-24, 24, 24, 24); l(-14, 16, -14, 0); l(0, 16, 0, -20); l(14, 16, 14, -8)
        case "clipboard":
            c.roundEdge(ppBox(x - 20, y - 22, x + 20, y + 28), 6, t, 6)
            c.roundEdge(ppBox(x - 9, y - 30, x + 9, y - 18), 4, t, 6)
            l(-10, 4, -3, 12, 11, -4)
        case "swap":
            l(-22, -10, 20, -10); l(10, -20, 20, -10, 10, 0); l(22, 12, -20, 12); l(-10, 2, -20, 12, -10, 22)
        default:
            let p = UIBezierPath()
            p.move(to: CGPoint(x: x - 16, y: y - 24)); p.addLine(to: CGPoint(x: x + 16, y: y - 24)); p.addLine(to: CGPoint(x: x + 16, y: y - 6))
            p.addQuadCurve(to: CGPoint(x: x, y: y + 10), controlPoint: CGPoint(x: x + 16, y: y + 10))
            p.addQuadCurve(to: CGPoint(x: x - 16, y: y - 6), controlPoint: CGPoint(x: x - 16, y: y + 10))
            p.close(); p.lineWidth = 6; p.lineJoinStyle = .round
            ppColor(t).setStroke(); p.stroke()
            l(-16, -18, -26, -18, -22, -4); l(16, -18, 26, -18, 22, -4); l(0, 10, 0, 20); l(-12, 24, 12, 24)
        }
    }

    // MARK: the deadline reminder

    /// How long is left, as the card and the title say it.
    static func left(_ mins: Int) -> (figure: String, unit: String) {
        if mins == 1440 { return ("24", "HOURS") }
        if mins % 1440 == 0 { return (String(mins / 1440), "DAYS") }
        if mins >= 60 && mins % 60 == 0 { return (String(mins / 60), mins == 60 ? "HOUR" : "HOURS") }
        return (String(mins), "MINS")
    }

    static func deadline(gw: Int, mins: Int, when: String, test: Bool) -> AlertCard {
        let x0: CGFloat = 60, t = left(max(1, mins))
        let image = panel(460, orange) { c in
            icon(c, "clock", x0 + 30, 80, orange)
            var x = x0 + 80
            if test { x += pill(c, "TEST", x, 78) + 16 }
            c.level(gw > 0 ? "GW\(gw) DEADLINE" : "DEADLINE REMINDER", x, 78, headInk(orange))
            let big = test ? "REMINDERS ON" : "IN \(t.figure) \(t.unit)", bk = Ink(size: 76, heavy: true).shrunk(big, 600, down: 44)
            c.text(big, x0, 196, bk)
            let wk = Ink(size: 38, color: line)
            c.text(wk.fit(test ? "Before every deadline" : when, 600), x0, 256, wk)
            for (i, job) in ["Make your transfers", "Set your captain"].enumerated() {
                let y = 336 + CGFloat(i) * 62
                c.roundEdge(ppBox(x0, y - 30, x0 + 34, y + 4), 8, lime, 4)
                c.text(job, x0 + 54, y, Ink(size: 36, color: cream))
            }
            let cx: CGFloat = 830, cy: CGFloat = 240, r: CGFloat = 114
            c.ring(cx, cy, r, 0x26FF_FFFF, 18)
            c.arc(cx, cy, r, test ? 0.9999 : max(0.04, min(1, 1 - CGFloat(mins) / 1440)), orange, 18)
            if test { c.lines([cx - r * 0.42, cy + r * 0.02, cx - r * 0.1, cy + r * 0.32, cx + r * 0.45, cy - r * 0.3], lime, 16) } else {
                c.centred(t.figure, cx, cy - r * 0.1, Ink(size: r * 0.78, heavy: true))
                c.centred(t.unit, cx, cy + r * 0.45, Ink(size: r * 0.22, color: soft, spacing: 0.12))
            }
        }
        return AlertCard(picture: image, thumb: ppBox(700, 110, 960, 370))
    }
}
