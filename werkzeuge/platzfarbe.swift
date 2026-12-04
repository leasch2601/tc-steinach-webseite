// Gleicht den Orange-/Rotton von Tennisplätzen in einem Foto an eine Zielfarbe an.
// Nutzung:
//   swift courtcolor.swift measure <bild>
//   swift courtcolor.swift apply <ein> <aus> <zielH> <zielS> <zielL> <kH> <kS> <kL> <qualität>
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

func smooth(_ a: Double, _ b: Double, _ x: Double) -> Double {
    let t = max(0, min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t)
}
func rgb2hsl(_ r: Double, _ g: Double, _ b: Double) -> (Double, Double, Double) {
    let mx = max(r, g, b), mn = min(r, g, b), l = (mx + mn) / 2
    if mx == mn { return (0, 0, l) }
    let d = mx - mn
    let s = l > 0.5 ? d / (2 - mx - mn) : d / (mx + mn)
    var h: Double
    if mx == r { h = (g - b) / d + (g < b ? 6 : 0) } else if mx == g { h = (b - r) / d + 2 } else { h = (r - g) / d + 4 }
    return (h * 60, s, l)
}
func hue2rgb(_ p: Double, _ q: Double, _ t0: Double) -> Double {
    var t = t0; if t < 0 { t += 1 }; if t > 1 { t -= 1 }
    if t < 1/6 { return p + (q - p) * 6 * t }
    if t < 1/2 { return q }
    if t < 2/3 { return p + (q - p) * (2/3 - t) * 6 }
    return p
}
func hsl2rgb(_ h0: Double, _ s: Double, _ l: Double) -> (Double, Double, Double) {
    if s == 0 { return (l, l, l) }
    let h = (h0.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360) / 360
    let q = l < 0.5 ? l * (1 + s) : l + s - l * s, p = 2 * l - q
    return (hue2rgb(p, q, h + 1/3), hue2rgb(p, q, h), hue2rgb(p, q, h - 1/3))
}
func hdiff(_ a: Double, _ b: Double) -> Double { var d = (a - b).truncatingRemainder(dividingBy: 360); if d > 180 { d -= 360 }; if d < -180 { d += 360 }; return d }

// Gewicht: wie sehr ein Pixel "Platzfarbe" ist
var WC = 12.0, WF = 14.0, WZ = 26.0   // Farbton-Fenster: Mitte, voll bis, null ab
if let e = ProcessInfo.processInfo.environment["WIN"] { let p = e.split(separator: ",").map { Double($0)! }; WC = p[0]; WF = p[1]; WZ = p[2] }
func weight(_ h: Double, _ sv: Double, _ l: Double) -> Double {
    let dh = abs(hdiff(h, WC))
    let hw = 1 - smooth(WF, WZ, dh)
    let sw = smooth(0.36, 0.56, sv)
    let lw = smooth(0.10, 0.22, l) * (1 - smooth(0.86, 0.96, l))
    return hw * sw * lw
}

let args = CommandLine.arguments
let mode = args[1]
let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: args[2]) as CFURL, nil)!
let props = CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [CFString: Any] ?? [:]
let img = CGImageSourceCreateImageAtIndex(src, 0, nil)!
let W = img.width, H = img.height
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
var buf = [UInt8](repeating: 0, count: W * H * 4)
let ctx = CGContext(data: &buf, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4, space: cs,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.draw(img, in: CGRect(x: 0, y: 0, width: W, height: H))

var sw = 0.0, sx = 0.0, sy = 0.0, ss = 0.0, sl = 0.0
for i in stride(from: 0, to: buf.count, by: 4) {
    let r = Double(buf[i]) / 255, g = Double(buf[i+1]) / 255, b = Double(buf[i+2]) / 255
    let (h, s, l) = rgb2hsl(r, g, b)
    let mx = max(r, g, b), sv = mx == 0 ? 0 : (mx - min(r, g, b)) / mx
    let w = weight(h, sv, l)
    if w > 0 { sw += w; sx += w * cos(h * .pi / 180); sy += w * sin(h * .pi / 180); ss += w * s; sl += w * l }
}
let meanH = (atan2(sy, sx) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)
let meanS = ss / max(sw, 1e-9), meanL = sl / max(sw, 1e-9)
let share = sw / Double(W * H)
if mode == "measure" {
    let (r, g, b) = hsl2rgb(meanH, meanS, meanL)
    print(String(format: "%@  Anteil %.0f%%  H %.1f  S %.2f  L %.2f  ~ #%02x%02x%02x", (args[2] as NSString).lastPathComponent, share * 100, meanH, meanS, meanL, Int(r*255), Int(g*255), Int(b*255)))
    exit(0)
}
let tH = Double(args[4])!, tS = Double(args[5])!, tL = Double(args[6])!
let kH = Double(args[7])!, kS = Double(args[8])!, kL = Double(args[9])!
let q = Double(args[10])!
let dH = hdiff(tH, meanH) * kH
let sF = 1 + (tS / meanS - 1) * kS
let dL = (tL - meanL) * kL
for i in stride(from: 0, to: buf.count, by: 4) {
    let r = Double(buf[i]) / 255, g = Double(buf[i+1]) / 255, b = Double(buf[i+2]) / 255
    let (h, s, l) = rgb2hsl(r, g, b)
    let mx = max(r, g, b), sv = mx == 0 ? 0 : (mx - min(r, g, b)) / mx
    let w = weight(h, sv, l)
    if w <= 0.001 { continue }
    let h2 = h + w * dH
    let s2 = max(0, min(1, s * (1 + w * (sF - 1))))
    let l2 = max(0, min(1, l + w * dL))
    let (r2, g2, b2) = hsl2rgb(h2, s2, l2)
    buf[i] = UInt8(max(0, min(255, (r2 * 255).rounded())))
    buf[i+1] = UInt8(max(0, min(255, (g2 * 255).rounded())))
    buf[i+2] = UInt8(max(0, min(255, (b2 * 255).rounded())))
}
let out = ctx.makeImage()!
let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: args[3]) as CFURL, UTType.jpeg.identifier as CFString, 1, nil)!
var outProps: [CFString: Any] = [kCGImageDestinationLossyCompressionQuality: q]
if let o = props[kCGImagePropertyOrientation] { outProps[kCGImagePropertyOrientation] = o }
CGImageDestinationAddImage(dest, out, outProps as CFDictionary)
CGImageDestinationFinalize(dest)
print(String(format: "%@  vorher H %.1f S %.2f L %.2f  ->  dH %.1f  S x%.2f  dL %.3f", (args[2] as NSString).lastPathComponent, meanH, meanS, meanL, dH, sF, dL))
