import Foundation
import QuartzCore
import SwiftUI

struct Probe { let name: String; let w: CGFloat; let h: CGFloat; let tl: CGFloat; let tr: CGFloat; let br: CGFloat; let bl: CGFloat }

let probes: [Probe] = [
  Probe(name: "control-uniform16-100x64", w: 100, h: 64, tl: 16, tr: 16, br: 16, bl: 16),
  Probe(name: "leaf-350x64", w: 350, h: 64, tl: 40, tr: 4, br: 40, bl: 0),
  Probe(name: "tab-350x64", w: 350, h: 64, tl: 28, tr: 28, br: 6, bl: 6),
  Probe(name: "image-350x100", w: 350, h: 100, tl: 48, tr: 16, br: 48, bl: 16),
  Probe(name: "curves-160x72", w: 160, h: 72, tl: 36, tr: 16, br: 36, bl: 16),
  Probe(name: "oversized-350x44", w: 350, h: 44, tl: 80, tr: 16, br: 16, bl: 80),
  Probe(name: "tl40-only-300x44", w: 300, h: 44, tl: 40, tr: 0, br: 0, bl: 0),
]

func s17(_ p: Probe, _ c: CALayerCornerCurve) -> CornerShape { CornerShape(topLeft: p.tl, topRight: p.tr, bottomRight: p.br, bottomLeft: p.bl, curve: c) }
func s16(_ p: Probe) -> CornerShape16 { CornerShape16(topLeft: p.tl, topRight: p.tr, bottomRight: p.br, bottomLeft: p.bl, curve: .continuous) }

func compare(_ a: CGPath, _ b: CGPath, w: CGFloat, h: CGFloat) -> (Double, Double, Double, CGFloat) {
  let step: CGFloat = 0.25
  var na = 0, nb = 0, nd = 0
  var depth: CGFloat = 0
  var y = step / 2
  while y < h {
    var x = step / 2
    while x < w {
      let pt = CGPoint(x: x, y: y)
      let ia = a.contains(pt), ib = b.contains(pt)
      if ia { na += 1 }
      if ib { nb += 1 }
      if ia != ib { nd += 1; depth = max(depth, min(x, w - x, y, h - y)) }
      x += step
    }
    y += step
  }
  let cell = Double(step * step)
  return (Double(na) * cell, Double(nb) * cell, Double(nd) * cell, depth)
}

func fmt(_ v: Double) -> String { String(format: "%.2f", v) }

// fitted() check for the oversized example.
let over = probes[5]
let f = s17(over, .circular).fitted(to: CGSize(width: over.w, height: over.h))
print("fitted oversized: tl=\(fmt(f.topLeft)) tr=\(fmt(f.topRight)) br=\(fmt(f.bottomRight)) bl=\(fmt(f.bottomLeft))")
let fittedOK = abs(f.topLeft - 22) < 0.001 && abs(f.bottomLeft - 22) < 0.001 && abs(f.topRight - 4.4) < 0.001 && abs(f.bottomRight - 4.4) < 0.001
print("ASSERT fitted CSS scale: \(fittedOK ? "PASS" : "FAIL")")

var controlOK = true
for p in probes {
  let rect = CGRect(x: 0, y: 0, width: p.w, height: p.h)
  let p17 = s17(p, .continuous).path(in: rect)
  let p16 = s16(p).path(in: rect)
  let pc = s17(p, .circular).path(in: rect)
  let (a17, a16, d, depth) = compare(p17, p16, w: p.w, h: p.h)
  let (_, ac, dc, depthc) = compare(p17, pc, w: p.w, h: p.h)
  let flag = depth > 1.0 ? "LARGE" : "small"
  print("\(p.name): rect=\(fmt(Double(p.w * p.h))) area17=\(fmt(a17)) area16=\(fmt(a16)) areaCirc=\(fmt(ac)) | ios16-vs-ios17 diff=\(fmt(d))pt2 depth=\(fmt(Double(depth)))pt [\(flag)] | circ-vs-ios17 diff=\(fmt(dc))pt2 depth=\(fmt(Double(depthc)))pt")
  if p.name.hasPrefix("control") && d > 2.0 { controlOK = false }
  if p.name.hasPrefix("tl40") {
    let pt = CGPoint(x: 2, y: 20)
    print("  contains(2,20): circular=\(pc.contains(pt)) ios17=\(p17.contains(pt)) ios16=\(p16.contains(pt))")
    let pt2 = CGPoint(x: 6, y: 10)
    print("  contains(6,10): circular=\(pc.contains(pt2)) ios17=\(p17.contains(pt2)) ios16=\(p16.contains(pt2))")
  }
}
print("ASSERT control uniform matches: \(controlOK ? "PASS" : "FAIL")")
if !fittedOK { exit(3) }
if !controlOK { exit(2) }
