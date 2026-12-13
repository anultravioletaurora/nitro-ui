import Foundation

var failures = 0

// Mimics updatePropsOnView: run the changed prop setters in prop order, then afterUpdate through the protocol.
func render(_ name: String, _ v: HybridNativeLiquidGlassView, _ setters: [(HybridNativeLiquidGlassView) -> Void]) -> [String] {
  glassLog.removeAll()
  for s in setters { s(v) }
  let erased: any View = v
  erased.afterUpdate()
  let out = glassLog
  print("[\(name)] calls=\(out.count)")
  for l in out { print("    \(l)") }
  return out
}

func check(_ name: String, _ cond: Bool) {
  print(cond ? "PASS \(name)" : "FAIL \(name)")
  if !cond { failures += 1 }
}

let v = try HybridNativeLiquidGlassView()
let mount = render("mount effect=regular animated=true", v, [{ $0.effect = .regular }, { $0.animated = true }])
check("mount applies glass once", mount.count == 1)

// Issue #1451 case 1: effect then animated=false in one render.
let c1 = render("effect=clear, animated=false", v, [{ $0.effect = .clear }, { $0.animated = false }])
check("effect+animated=false uses animated=false", c1.count == 1 && c1[0].hasPrefix("update effect=clear animated=false"))

// Issue #1451 case 2: effect, animated, animationDuration in one render.
let c2 = render("effect=regular, animated=true, duration=2", v, [{ $0.effect = .regular }, { $0.animated = true }, { $0.animationDuration = 2.0 }])
check("effect+animated+duration uses animated=true duration=2.0", c2.count == 1 && c2[0].hasPrefix("update effect=regular animated=true duration=2.0"))

// Reverse prop order.
let c3 = render("animated=false, effect=clear (reversed order)", v, [{ $0.animated = false }, { $0.effect = .clear }])
check("reversed order uses animated=false", c3.count == 1 && c3[0].hasPrefix("update effect=clear animated=false"))

// tintColor with animated change.
let c4 = render("tintColor, animated=true, duration=nil", v, [{ $0.tintColor = Double(0xff0000ff) }, { $0.animated = true }, { $0.animationDuration = nil }])
check("tint+animated uses new animation values", c4.count == 1 && c4[0].hasPrefix("update effect=clear animated=true duration=nil") && c4[0].contains("tint=ff0000ff"))

// Non-glass prop only: no effect work, flags reset from previous update.
let c5 = render("colorScheme=dark only", v, [{ $0.colorScheme = .dark }])
check("colorScheme-only update does not touch the effect", c5.isEmpty && v.view.overrideUserInterfaceStyle == .dark)

let c6 = render("animated=false only", v, [{ $0.animated = false }])
check("animated-only update does not touch the effect", c6.isEmpty)

// interactive + effect together: replace wins, single call.
let c7 = render("effect=regular, interactive=true", v, [{ $0.effect = .regular }, { $0.interactive = true }])
check("interactive+effect produces exactly one replace with new state", c7.count == 1 && c7[0].hasPrefix("replace effect=regular") && c7[0].contains("interactive=true"))

let c8 = render("interactive=false only", v, [{ $0.interactive = false }])
check("interactive-only update replaces once", c8.count == 1 && c8[0].hasPrefix("replace") && c8[0].contains("interactive=false"))

// effect=none with animation.
let c9 = render("animated=true, effect=none", v, [{ $0.effect = .none }, { $0.animated = true }])
check("effect=none dematerializes with animated=true", c9.count == 1 && c9[0].hasPrefix("update effect=none animated=true"))

// Fresh mount with non-default props in JSX order.
let w = try HybridNativeLiquidGlassView()
let c10 = render("fresh mount effect=clear animated=false duration=0.5", w, [{ $0.effect = .clear }, { $0.animated = false }, { $0.animationDuration = 0.5 }])
check("fresh mount applies final props once", c10.count == 1 && c10[0].hasPrefix("update effect=clear animated=false duration=0.5"))

print("failures=\(failures)")
exit(failures == 0 ? 0 : 1)
