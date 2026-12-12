package com.margelo.nitro.renderer

/** Test double for the real ViewState; NitroScrollView only reads clipsContent from its tag. */
class ViewState {
  internal val clipsContent: Boolean = false
}

/** Test double recording dismiss() calls made by the real dismissKeyboardForDrag. */
internal class KeyboardDismissal {
  val calls = mutableListOf<Pair<Boolean, Boolean>>()
  var onDismiss: (() -> Unit)? = null
  fun dismiss(animated: Boolean, keepFocus: Boolean) {
    calls.add(animated to keepFocus)
    onDismiss?.invoke()
  }
}

internal object AndroidHost {
  var keyboardDismissal: KeyboardDismissal? = null
}
