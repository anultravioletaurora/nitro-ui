internal import Foundation
internal import NitroModules
internal import UIKit
internal import NitroLayout

/// Hosts a `UIButton` configured with a `UIButton.Configuration`. The button fills its laid-out frame.
final class HybridButton: HybridButtonSpec {
  typealias AllowedChildrenType = Never

  let view: UIButton
  let layoutNode: LayoutNode
  var parentReference: (any HybridViewSpec)?
  var gestureRecognizers: [any HybridGestureRecognizerSpec] = []

  private let control: UIButton
  private var listeners: [UUID: any Callback<(), Void>] = [:]
  private var style: ButtonStyle = .plain
  private var size: ButtonControlSize = .regular

  override init() throws {
    let control = UIButton(configuration: Self.configuration(for: .plain))
    self.control = control
    view = control
    layoutNode = LayoutNode(measure: { width, widthMode, height, heightMode in
      let availableWidth = widthMode == NLMeasureUndefined
        ? CGFloat.greatestFiniteMagnitude
        : CGFloat(width)
      let availableHeight = heightMode == NLMeasureUndefined
        ? CGFloat.greatestFiniteMagnitude
        : CGFloat(height)
      let size = control.sizeThatFits(CGSize(width: availableWidth, height: availableHeight))
      var measuredWidth = Float(size.width)
      var measuredHeight = Float(size.height)

      if widthMode == NLMeasureExactly {
        measuredWidth = width
      } else if widthMode == NLMeasureAtMost {
        measuredWidth = min(measuredWidth, width)
      }

      if heightMode == NLMeasureExactly {
        measuredHeight = height
      } else if heightMode == NLMeasureAtMost {
        measuredHeight = min(measuredHeight, height)
      }

      return NLSize(width: measuredWidth, height: measuredHeight)
    })
    try super.init()
    control.addAction(UIAction { [weak self] _ in self?.emitPress() }, for: .touchUpInside)
  }

  var title: String? {
    get { control.configuration?.title }
    set {
      guard control.configuration?.title != newValue else { return }
      control.configuration?.title = newValue
      layoutNode.markDirty()
    }
  }

  var buttonStyle: ButtonStyle {
    get { style }
    set {
      guard style != newValue else { return }
      style = newValue
      applyConfiguration()
    }
  }

  var controlSize: ButtonControlSize {
    get { size }
    set {
      guard size != newValue else { return }
      size = newValue
      control.configuration?.buttonSize = Self.buttonSize(for: newValue)
      layoutNode.markDirty()
    }
  }

  var isEnabled: Bool {
    get { control.isEnabled }
    set { control.isEnabled = newValue }
  }

  func setFrame(frame: Frame) throws {
    view.bounds.size = CGSize(width: frame.width, height: frame.height)
    view.center = CGPoint(x: frame.x + frame.width / 2, y: frame.y + frame.height / 2)
  }

  func addOnPressListener(listener: any Callback<(), Void>) throws -> ListenerSubscription {
    let id = UUID()
    listeners[id] = listener
    let remove: any Callback<(), Void> = .native { [weak self] in
      self?.listeners.removeValue(forKey: id)
    }
    return ListenerSubscription(remove: remove)
  }

  /// Rebuilds the configuration for the current style, keeping the title and control size.
  private func applyConfiguration() {
    var configuration = Self.configuration(for: style)
    configuration.title = control.configuration?.title
    configuration.buttonSize = Self.buttonSize(for: size)
    control.configuration = configuration
    layoutNode.markDirty()
  }

  private func emitPress() {
    let currentListeners = Array(listeners.values)
    for listener in currentListeners {
      do {
        try listener.callSync()
      } catch {
        UIErrorHandler.report(error)
      }
    }
  }

  private static func configuration(for style: ButtonStyle) -> UIButton.Configuration {
    switch style {
    case .plain:
      return .plain()
    case .gray:
      return .gray()
    case .tinted:
      return .tinted()
    case .filled:
      return .filled()
    case .bordered:
      return .bordered()
    case .glass:
      if #available(iOS 26.0, *) {
        return .glass()
      }
      return .gray()
    case .prominentglass:
      if #available(iOS 26.0, *) {
        return .prominentGlass()
      }
      return .filled()
    }
  }

  private static func buttonSize(for size: ButtonControlSize) -> UIButton.Configuration.Size {
    switch size {
    case .mini:
      return .mini
    case .small:
      return .small
    case .regular:
      return .medium
    case .large:
      return .large
    }
  }
}
