//
//  HybridScrollView.swift
//  NitroUIRenderer
//
//  Created by Hanno Gödecke on 29.09.2026.
//
// .contentSize is set by HybridScrollViewContent

import Foundation
import UIKit
import NitroModules

final class HybridScrollView: HybridScrollViewSpec {
  typealias AllowedChildrenType = any ScrollViewContent

  let view = UIScrollView()

  private var scrollDelegate: ScrollEventDelegate?

  func setOnScroll(callback: (any Callback<ScrollEvent, Void>)?) throws {
    scrollDelegate = callback.map(ScrollEventDelegate.init)
    view.delegate = scrollDelegate
  }

  let layoutNode: LayoutNode = LayoutNode()
  var parentReference: (any HybridViewSpec)?
  var gestureRecognizers: [any HybridGestureRecognizerSpec] = []

  var showsVerticalScrollIndicator: Bool {
    get { view.showsVerticalScrollIndicator }
    set { view.showsVerticalScrollIndicator = newValue }
  }

  var showsHorizontalScrollIndicator: Bool {
    get { view.showsHorizontalScrollIndicator }
    set { view.showsHorizontalScrollIndicator = newValue }
  }

  var contentInsetAdjustmentBehavior: ContentInsetAdjustmentBehavior = .automatic {
    didSet {
      switch contentInsetAdjustmentBehavior {
      case .automatic: view.contentInsetAdjustmentBehavior = .automatic
      case .scrollableaxes: view.contentInsetAdjustmentBehavior = .scrollableAxes
      case .never: view.contentInsetAdjustmentBehavior = .never
      case .always: view.contentInsetAdjustmentBehavior = .always
      }
    }
  }

  // Only Android uses this.
  var isNestedScrollingEnabled: Bool?

  func setFrame(frame: Frame) throws {
    guard CATransform3DIsIdentity(view.transform3D) else {
      let baseView: any View = self
      try baseView.setFrame(frame: frame)
      return
    }
    // Setting the size and then the center would pass through a frame in between. UIKit adjusts the content inset
    // for that frame and rounds the offset to a pixel, which can leave the content a fraction of a point from the top.
    view.frame = CGRect(x: frame.x, y: frame.y, width: frame.width, height: frame.height)
  }
}
