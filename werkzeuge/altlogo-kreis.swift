// Altes Vereinslogo: Farben tauschen und als Kreis ausschneiden.
// Aufruf: altlogo_kreis <original.jpg> <ausgabe.png> <groesse> <cx> <cy> <radius>
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let a = CommandLine.arguments
let S = Int(a[3])!, cx = Double(a[4])!, cy = Double(a[5])!, R = Double(a[6])!
let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: a[1]) as CFURL, nil)!
let img = CGImageSourceCreateImageAtIndex(src, 0, nil)!
let W = img.width, H = img.height
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
var px = [UInt8](repeating: 0, count: W * H * 4)
CGContext(data: &px, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4, space: cs,
          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!.draw(img, in: CGRect(x: 0, y: 0, width: W, height: H))

typealias C = (Double, Double, Double)
let ballX = 342.5, ballY = 106.3, ballR = 34.4   // Ball im Original
// Farben im alten Logo  ->  neue Farben
let from: [C] = [(0, 0, 0), (246, 144, 31), (255, 255, 255), (251, 231, 50), (35, 31, 32)]
let to:   [C] = [(28, 42, 54), (226, 112, 63), (255, 255, 255), (251, 231, 50), (28, 42, 54)]   // Schwarz und Schläger-Schwarz -> Tinte, Orange -> Red Court, Weiß, Ballgelb

func sample(_ x: Double, _ y: Double) -> C {   // bilinear, außerhalb = schwarz
  let x0 = Int(floor(x)), y0 = Int(floor(y)); let fx = x - Double(x0), fy = y - Double(y0)
  var r = 0.0, g = 0.0, b = 0.0
  for (dx, dy, w) in [(0, 0, (1-fx)*(1-fy)), (1, 0, fx*(1-fy)), (0, 1, (1-fx)*fy), (1, 1, fx*fy)] {
    let xx = x0 + dx, yy = y0 + dy
    if xx < 0 || yy < 0 || xx >= W || yy >= H || w == 0 { continue }
    let i = (yy * W + xx) * 4
    r += w * Double(px[i]); g += w * Double(px[i+1]); b += w * Double(px[i+2])
  }
  return (r, g, b)
}
func recolor(_ c: C) -> C {   // nächstgelegene Mischung zweier Logofarben suchen und neu mischen
  var best = Double.infinity, out: C = c
  // nur Farbpaare, die im Logo wirklich aneinandergrenzen
  for (i, j) in [(0, 1), (4, 1), (0, 4), (1, 2), (1, 3), (3, 2)] { do {
    let p = from[i], q = from[j]; let d = (q.0-p.0, q.1-p.1, q.2-p.2)
    let dd = d.0*d.0 + d.1*d.1 + d.2*d.2
    var t = ((c.0-p.0)*d.0 + (c.1-p.1)*d.1 + (c.2-p.2)*d.2) / dd; t = min(1, max(0, t))
    if t < 0.12 { t = 0 } else if t > 0.88 { t = 1 }   // JPEG-Rauschen in Flächen glätten
    let tt = t
    let e = (c.0-p.0-t*d.0, c.1-p.1-t*d.1, c.2-p.2-t*d.2); let dist = e.0*e.0 + e.1*e.1 + e.2*e.2
    if dist < best { best = dist; let u = to[i], v = to[j]; out = (u.0+tt*(v.0-u.0), u.1+tt*(v.1-u.1), u.2+tt*(v.2-u.2)) }
  }}
  return out
}
var o = [UInt8](repeating: 0, count: S * S * 4)
let scale = 2 * R / Double(S), half = Double(S) / 2
for v in 0..<S { for u in 0..<S {
  let dx = Double(u) + 0.5 - half, dy = Double(v) + 0.5 - half
  let alpha = min(1, max(0, half - sqrt(dx*dx + dy*dy)))        // weicher Kreisrand
  if alpha <= 0 { continue }
  // 2x2 Unterabtastung für saubere Kanten
  var acc: C = (0, 0, 0)
  for (ox, oy) in [(-0.25, -0.25), (0.25, -0.25), (-0.25, 0.25), (0.25, 0.25)] {
    let sx = cx - R + (Double(u) + 0.5 + ox) * scale - 0.5, sy = cy - R + (Double(v) + 0.5 + oy) * scale - 0.5
    var c = recolor(sample(sx, sy))
    // Der Ball stößt im Original an den Bildrand und die Naht ragt hinaus: rechts vom Quadrat
    // nur das zeigen, was im Ballkreis liegt, sonst Hintergrund.
    if sx > 364.5 && sy > 60 && sy < 152 {
      let d = sqrt((sx - ballX) * (sx - ballX) + (sy - ballY) * (sy - ballY)) - ballR
      let cov = min(1, max(0, 0.5 - d))
      let bg = to[0]
      c = (bg.0 + cov * (c.0 - bg.0), bg.1 + cov * (c.1 - bg.1), bg.2 + cov * (c.2 - bg.2))
    }
    acc = (acc.0 + c.0/4, acc.1 + c.1/4, acc.2 + c.2/4)
  }
  let i = (v * S + u) * 4
  o[i] = UInt8(min(255, (acc.0 * alpha).rounded())); o[i+1] = UInt8(min(255, (acc.1 * alpha).rounded()))
  o[i+2] = UInt8(min(255, (acc.2 * alpha).rounded())); o[i+3] = UInt8((alpha * 255).rounded())
}}
let out = CGContext(data: &o, width: S, height: S, bitsPerComponent: 8, bytesPerRow: S * 4, space: cs,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!.makeImage()!
let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: a[2]) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, out, nil); CGImageDestinationFinalize(dest)
print("ok", a[2])
