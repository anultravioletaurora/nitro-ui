package com.margelo.nitro.renderer

// Test doubles for the symbols NitroScrollView.kt uses. The real dismissKeyboardForDrag applies the same ON_DRAG filter.
enum class KeyboardDismissMode { NONE, ON_DRAG, INTERACTIVE }

class ViewState { internal val clipsContent: Boolean = false }

object DismissRecorder { var count = 0 }

internal fun dismissKeyboardForDrag(mode: KeyboardDismissMode) {
  if (mode != KeyboardDismissMode.ON_DRAG) return
  DismissRecorder.count++
}
