// Test doubles for UIKit and NitroUIRenderer so the real HybridNativeLiquidGlassView.swift compiles standalone.
final class UIColor {
  let rgba: UInt32
  init(rgba: UInt32) { self.rgba = rgba }
}
enum UIUserInterfaceStyle { case unspecified, light, dark }

class UIView {
  var subviews: [UIView] = []
  weak var superview: UIView?
  init() {}
  func addSubview(_ v: UIView) { v.removeFromSuperview(); subviews.append(v); v.superview = self }
  func insertSubview(_ v: UIView, belowSubview below: UIView) {
    v.removeFromSuperview()
    let i = subviews.firstIndex { $0 === below } ?? subviews.count
    subviews.insert(v, at: i)
    v.superview = self
  }
  func removeFromSuperview() { superview?.subviews.removeAll { $0 === self }; superview = nil }
}

enum LiquidGlassEffect { case regular, clear, none }
enum LiquidGlassColorScheme { case light, dark, system }
final class LayoutNode { init() {} }
protocol HybridGestureRecognizerSpec: AnyObject {}

protocol View: AnyObject {
  associatedtype ViewType: UIView
  associatedtype AllowedChildrenType
  var view: ViewType { get }
  var parentReference: (any View)? { get set }
  func afterUpdate()
}
// Mirrors NitroUIRenderer's default `func afterUpdate() {}` in View.swift.
extension View { func afterUpdate() {} }
typealias HybridViewSpec = View
class HybridNativeLiquidGlassViewSpec_base { init() throws {} }
typealias HybridNativeLiquidGlassViewSpec = HybridNativeLiquidGlassViewSpec_base & View

var glassLog: [String] = []

// Recording double: logs the state that updateEffect/replaceEffect would use.
final class LiquidGlassEffectView: UIView {
  var glassEffect: LiquidGlassEffect = .regular
  var isInteractive = false
  var glassTintColor: UIColor?
  var animatesChanges = true
  var animationDuration: Double?
  var overrideUserInterfaceStyle: UIUserInterfaceStyle = .unspecified
  let contentView = UIView()
  init(effect: Any?) { super.init() }
  private func state() -> String {
    let d = animationDuration.map { "\($0)" } ?? "nil"
    let t = glassTintColor.map { String($0.rgba, radix: 16) } ?? "nil"
    return "effect=\(glassEffect) animated=\(animatesChanges) duration=\(d) interactive=\(isInteractive) tint=\(t)"
  }
  func updateEffect() { glassLog.append("update " + state()) }
  func replaceEffect() { glassLog.append("replace " + state()) }
}
