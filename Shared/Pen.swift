// Point Poacher iPhone app v1.1.0 - Pen.swift
// Drawing for the alert cards: a sheet with the origin at the top left, sizes in card units (a card is 1000 wide), text
// placed by its baseline. AlertCard draws everything with it.
import CoreText
import UIKit

/// A colour written as 0xAARRGGBB.
func ppColor(_ argb: UInt32) -> UIColor {
    UIColor(red: CGFloat((argb >> 16) & 0xFF) / 255, green: CGFloat((argb >> 8) & 0xFF) / 255,
            blue: CGFloat(argb & 0xFF) / 255, alpha: CGFloat((argb >> 24) & 0xFF) / 255)
}

/// "#RRGGBB" or "#AARRGGBB" as 0xAARRGGBB, or the value given when it can't be read.
func ppHex(_ s: String, _ fallback: UInt32) -> UInt32 {
    guard s.hasPrefix("#"), let v = UInt32(s.dropFirst(), radix: 16) else { return fallback }
    switch s.count {
    case 7: return 0xFF00_0000 | v
    case 9: return v
    default: return fallback
    }
}

/// A box by its four edges.
func ppBox(_ l: CGFloat, _ t: CGFloat, _ r: CGFloat, _ b: CGFloat) -> CGRect { CGRect(x: l, y: t, width: r - l, height: b - t) }

/// How a piece of text is drawn: Poppins SemiBold or Regular, its size and colour, extra weight, spacing and slant.
struct Ink {
    var semi = true
    var size: CGFloat = 30
    var color: UInt32 = 0xFFFF_FFFF
    var heavy = false
    /// Extra room between letters, as a share of the size.
    var spacing: CGFloat = 0
    var slant: CGFloat = 0

    private static var registered = false
    private static func register() {
        if registered { return }
        registered = true
        for n in ["Poppins-SemiBold", "Poppins-Regular"] {
            if let u = Bundle.main.url(forResource: n, withExtension: "ttf") {
                CTFontManagerRegisterFontsForURL(u as CFURL, .process, nil)
            }
        }
    }

    var font: UIFont {
        Ink.register()
        return UIFont(name: semi ? "Poppins-SemiBold" : "Poppins-Regular", size: size)
            ?? .systemFont(ofSize: size, weight: semi ? .semibold : .regular)
    }

    func line(_ t: String) -> CTLine {
        let c = ppColor(color)
        var at: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: c]
        if heavy { at[.strokeWidth] = -3.1; at[.strokeColor] = c }
        if spacing != 0 { at[.kern] = spacing * size }
        if slant != 0 { at[.obliqueness] = slant }
        return CTLineCreateWithAttributedString(NSAttributedString(string: t, attributes: at))
    }

    func width(_ t: String) -> CGFloat {
        if t.isEmpty { return 0 }
        let w = CGFloat(CTLineGetTypographicBounds(line(t), nil, nil, nil))
        return spacing == 0 ? w : w - spacing * size
    }

    /// From the middle of a line of capitals up to its baseline.
    var middle: CGFloat { (font.ascender + font.descender) / 2 }

    /// The text, cut short with an ellipsis when it is wider than this.
    func fit(_ t: String, _ most: CGFloat) -> String {
        if width(t) <= most { return t }
        var e = t
        while !e.isEmpty && width(e + "\u{2026}") > most { e.removeLast() }
        while e.last == " " { e.removeLast() }
        return e + "\u{2026}"
    }

    /// The text over at most n lines, the last one cut short when it runs over.
    func wrap(_ t: String, _ most: CGFloat, _ n: Int) -> [String] {
        let words = t.split(separator: " ").map(String.init)
        var out: [String] = [], cur = "", i = 0
        while i < words.count {
            let next = cur.isEmpty ? words[i] : cur + " " + words[i]
            if width(next) <= most || cur.isEmpty { cur = next; i += 1 } else {
                out.append(cur); cur = ""
                if out.count == n - 1 { break }
            }
        }
        if out.count < n {
            let rest = ([cur] + words.dropFirst(i)).filter { !$0.isEmpty }.joined(separator: " ")
            if !rest.isEmpty { out.append(fit(rest, most)) }
        }
        return out.map { fit($0, most) }
    }

    func sized(_ s: CGFloat) -> Ink { var k = self; k.size = s; return k }
    func colored(_ c: UInt32) -> Ink { var k = self; k.color = c; return k }

    /// The largest size, stepping down, at which the text is no wider than this.
    func shrunk(_ t: String, _ most: CGFloat, down to: CGFloat, by step: CGFloat = 2) -> Ink {
        var k = self
        while k.width(t) > most && k.size > to { k.size -= step }
        return k
    }
}

/// One picture being drawn.
struct Sheet {
    let g: CGContext

    static func draw(_ w: CGFloat, _ h: CGFloat, _ f: (Sheet) -> Void) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        return UIGraphicsImageRenderer(size: CGSize(width: w, height: h), format: format).image { f(Sheet(g: $0.cgContext)) }
    }

    // Shapes
    func fill(_ r: CGRect, _ c: UInt32) { g.setFillColor(ppColor(c).cgColor); g.fill(r) }
    func round(_ r: CGRect, _ k: CGFloat, _ c: UInt32) {
        g.setFillColor(ppColor(c).cgColor)
        g.addPath(UIBezierPath(roundedRect: r, cornerRadius: k).cgPath)
        g.fillPath()
    }
    func roundEdge(_ r: CGRect, _ k: CGFloat, _ c: UInt32, _ w: CGFloat) {
        g.setStrokeColor(ppColor(c).cgColor); g.setLineWidth(w)
        g.addPath(UIBezierPath(roundedRect: r, cornerRadius: k).cgPath)
        g.strokePath()
    }
    func disc(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ c: UInt32) {
        g.setFillColor(ppColor(c).cgColor)
        g.fillEllipse(in: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r))
    }
    func ring(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ c: UInt32, _ w: CGFloat) {
        g.setStrokeColor(ppColor(c).cgColor); g.setLineWidth(w)
        g.strokeEllipse(in: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r))
    }
    /// Part of a ring, starting at the top and going clockwise. share: 0 to 1.
    func arc(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ share: CGFloat, _ c: UInt32, _ w: CGFloat) {
        g.setStrokeColor(ppColor(c).cgColor); g.setLineWidth(w); g.setLineCap(.round)
        g.addArc(center: CGPoint(x: x, y: y), radius: r, startAngle: -.pi / 2, endAngle: -.pi / 2 + 2 * .pi * share, clockwise: false)
        g.strokePath()
        g.setLineCap(.butt)
    }
    /// Joined lines with round ends, from points given as x, y, x, y ...
    func lines(_ p: [CGFloat], _ c: UInt32, _ w: CGFloat, closed: Bool = false) {
        g.setStrokeColor(ppColor(c).cgColor); g.setLineWidth(w); g.setLineCap(.round); g.setLineJoin(.round)
        trace(p, closed)
        g.strokePath()
        g.setLineCap(.butt); g.setLineJoin(.miter)
    }
    func shape(_ p: [CGFloat], _ c: UInt32) {
        g.setFillColor(ppColor(c).cgColor)
        trace(p, true)
        g.fillPath()
    }
    private func trace(_ p: [CGFloat], _ closed: Bool) {
        g.beginPath()
        g.move(to: CGPoint(x: p[0], y: p[1]))
        for i in stride(from: 2, to: p.count - 1, by: 2) { g.addLine(to: CGPoint(x: p[i], y: p[i + 1])) }
        if closed { g.closePath() }
    }
    func fade(_ r: CGRect, _ from: UInt32, _ to: UInt32, corner: CGFloat, slanted: Bool = false) {
        within(UIBezierPath(roundedRect: r, cornerRadius: corner)) {
            guard let gr = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                      colors: [ppColor(from).cgColor, ppColor(to).cgColor] as CFArray, locations: [0, 1]) else { return }
            g.drawLinearGradient(gr, start: CGPoint(x: r.minX, y: r.minY), end: CGPoint(x: slanted ? r.maxX : r.minX, y: r.maxY),
                                 options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        }
    }
    func within(_ p: UIBezierPath, _ f: () -> Void) {
        g.saveGState()
        g.addPath(p.cgPath)
        g.clip()
        f()
        g.restoreGState()
    }
    /// Everything drawn inside is this many times as big, about a point.
    func scaled(_ k: CGFloat, _ x: CGFloat, _ y: CGFloat, _ f: () -> Void) {
        g.saveGState()
        g.translateBy(x: x, y: y); g.scaleBy(x: k, y: k); g.translateBy(x: -x, y: -y)
        f()
        g.restoreGState()
    }

    // Words
    func text(_ t: String, _ x: CGFloat, _ y: CGFloat, _ k: Ink) {
        if t.isEmpty { return }
        g.saveGState()
        g.textMatrix = CGAffineTransform(scaleX: 1, y: -1)
        g.textPosition = CGPoint(x: x, y: y)
        CTLineDraw(k.line(t), g)
        g.restoreGState()
    }
    func centred(_ t: String, _ x: CGFloat, _ y: CGFloat, _ k: Ink) { text(t, x - k.width(t) / 2, y + k.middle, k) }
    /// Placed by its middle, starting at x.
    func level(_ t: String, _ x: CGFloat, _ y: CGFloat, _ k: Ink) { text(t, x, y + k.middle, k) }

    // Pictures
    func picture(_ i: UIImage, _ r: CGRect) { i.draw(in: r) }
    /// A picture whole inside a box, kept to its shape and centred, with a soft shadow or glow when asked.
    func contain(_ i: UIImage, _ box: CGRect, shadow: UInt32? = nil, blur: CGFloat = 0, down: CGFloat = 0) {
        let s = min(box.width / i.size.width, box.height / i.size.height)
        let w = i.size.width * s, h = i.size.height * s
        g.saveGState()
        if let c = shadow { g.setShadow(offset: CGSize(width: 0, height: down), blur: blur, color: ppColor(c).cgColor) }
        i.draw(in: CGRect(x: box.midX - w / 2, y: box.midY - h / 2, width: w, height: h))
        g.restoreGState()
    }
}
