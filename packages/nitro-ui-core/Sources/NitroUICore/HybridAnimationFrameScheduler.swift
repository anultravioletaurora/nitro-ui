internal import Foundation
internal import NitroModules
internal import NitroModulesCxx
internal import QuartzCore

/// Owns frame requests separately from the platform display link.
final class HybridAnimationFrameScheduler: HybridAnimationFrameSchedulerSpec {
  private let timeOrigin = CACurrentMediaTime()
  private let lock = NSLock()
  private var callbacks: [Double: any Callback<(Double), Void>] = [:]
  private var pendingIds: [Double] = []
  private var nextId: Double = 1
  private var displayLink: AnimationFrameDisplayLink?
  
  func requestAnimationFrame(callback: any Callback<(Double), Void>) throws -> Double {
    lock.lock()
    defer { lock.unlock() }

    if displayLink == nil {
      displayLink = try AnimationFrameDisplayLink { [weak self] timestamp in
        self?.fire(timestamp: timestamp)
      }
    }
    if callbacks.isEmpty {
      try displayLink?.start()
    }
    let id = nextId
    nextId += 1
    callbacks[id] = callback
    pendingIds.append(id)
    return id
  }

  func cancelAnimationFrame(id: Double) throws {
    lock.lock()
    defer { lock.unlock() }
    callbacks.removeValue(forKey: id)
    if callbacks.isEmpty {
      pendingIds.removeAll(keepingCapacity: true)
      displayLink?.stop()
    } else if pendingIds.count > 2 * callbacks.count + 64 {
      // Bound the queue if requests are repeatedly cancelled before a frame.
      pendingIds = pendingIds.filter { callbacks[$0] != nil }
    }
  }

  private func fire(timestamp: Double) {
    lock.lock()
    // Requests already arrive in ID order. Keep the next frame's IDs separate
    // while the dictionary remains live for cancellations during this frame.
    let ids = pendingIds
    pendingIds = []
    lock.unlock()

    let timestampMs = max(0, timestamp - timeOrigin) * 1_000
    for id in ids {
      lock.lock()
      let callback = callbacks.removeValue(forKey: id)
      lock.unlock()
      // Remove each request just before calling it so cancellation can affect
      // later callbacks, and newly requested callbacks wait for the next frame.
      do {
        try callback?.callSync(timestampMs)
      } catch {
        margelo.nitro.GlobalErrorHandler.reportError(.animationFrame, error.toCpp())
      }
    }

    lock.lock()
    if callbacks.isEmpty {
      displayLink?.stop()
    }
    lock.unlock()
  }

  func dispose() {
    lock.lock()
    callbacks.removeAll()
    pendingIds.removeAll()
    displayLink?.stop()
    displayLink = nil
    lock.unlock()
  }

  deinit {
    dispose()
  }
}
