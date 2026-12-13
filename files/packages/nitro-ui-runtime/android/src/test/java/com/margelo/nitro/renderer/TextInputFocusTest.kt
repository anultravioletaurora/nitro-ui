package com.margelo.nitro.renderer

import android.os.Looper
import android.view.View
import android.view.inputmethod.InputMethodManager
import android.widget.FrameLayout
import androidx.fragment.app.FragmentActivity
import com.margelo.nitro.core.RuntimeResources
import com.margelo.nitro.navigation.ShadowLayoutNode
import org.junit.After
import org.junit.Assert.assertFalse
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.annotation.LooperMode

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], shadows = [ShadowLayoutNode::class])
@LooperMode(LooperMode.Mode.PAUSED)
class TextInputFocusTest {
  private val controller = Robolectric.buildActivity(FragmentActivity::class.java)
  private val activity = controller.get()
  private val root = FrameLayout(activity)

  @Before fun attachHost() {
    activity.setTheme(com.google.android.material.R.style.Theme_Material3_DayNight_NoActionBar)
    controller.setup()
    activity.setContentView(root)
    // Harness: outside touch mode, clearFocus() moves focus to the first focusable view.
    // Give it a focusable sibling so it does not land back on the only input.
    val sink = View(activity)
    sink.isFocusable = true
    root.addView(sink, FrameLayout.LayoutParams(1, 1))
    AndroidHost.attach(activity) {}
    RuntimeResources.setActive(true)
    controller.windowFocusChanged(true)
    idle()
  }

  @After fun detachHost() {
    controller.pause()
    controller.stop()
    controller.destroy()
    AndroidHost.detach(activity, preserve = false)
    RuntimeResources.close()
  }

  private fun idle() = shadowOf(Looper.getMainLooper()).idle()

  private fun imm(input: HybridTextInput): InputMethodManager =
    input.nativeState.view.context.getSystemService(InputMethodManager::class.java)

  private fun keyboardShown(input: HybridTextInput) = shadowOf(imm(input)).isSoftInputVisible

  private fun resetKeyboard(input: HybridTextInput) {
    imm(input).hideSoftInputFromWindow(null, 0)
    assertFalse("harness: keyboard reset failed", keyboardShown(input))
  }

  @Test fun aNewDetachedInputFocusesOnceAttachedAndShowsTheKeyboard() {
    val input = HybridTextInput.create(false)
    val view = input.nativeState.view
    assertTrue("focus() on a new detached input should return true", input.focus())
    val focusedBeforeAttach = input.isFocused
    resetKeyboard(input)
    root.addView(view)
    idle()
    assertTrue("Expected the input to be focused after attach", input.isFocused)
    assertSame("Expected the attached input to be the focused view", view, root.findFocus())
    assertTrue("Expected a keyboard request after attach", keyboardShown(input))
    assertFalse("Expected isFocused to stay false before attach", focusedBeforeAttach)
  }

  @Test fun blurCancelsAWaitingFocusRequest() {
    val input = HybridTextInput.create(false)
    assertTrue("focus() on new detached input", input.focus())
    assertTrue("blur() on waiting input", input.blur())
    resetKeyboard(input)
    root.addView(input.nativeState.view)
    idle()
    assertFalse("Expected no focus after blur cancelled the request", input.isFocused)
    assertFalse("Expected no keyboard after blur cancelled the request", keyboardShown(input))
  }

  @Test fun anInputThatWasAttachedBeforeDoesNotWait() {
    val input = HybridTextInput.create(false)
    val view = input.nativeState.view
    root.addView(view)
    idle()
    root.removeView(view)
    idle()
    assertFalse("Expected focus() on a previously attached, detached input to return false", input.focus())
    root.addView(view)
    idle()
    assertFalse("Expected the re-attached input not to take focus later", input.isFocused)
  }

  @Test fun anAttachedButHiddenInputRefusesFocus() {
    val input = HybridTextInput.create(false)
    val container = FrameLayout(activity)
    container.addView(input.nativeState.view)
    root.addView(container)
    idle()
    container.visibility = View.GONE
    assertFalse("Expected focus() on a hidden attached input to return false", input.focus())
    assertFalse("Expected hidden input not focused", input.isFocused)
  }

  @Test fun aWaitingRequestIsDroppedWhenTheInputArrivesHidden() {
    val input = HybridTextInput.create(false)
    val container = FrameLayout(activity)
    container.visibility = View.GONE
    root.addView(container)
    idle()
    assertTrue("focus() on new detached input", input.focus())
    container.addView(input.nativeState.view)
    idle()
    assertFalse("Expected an input arriving hidden not to take focus", input.isFocused)
    container.visibility = View.VISIBLE
    idle()
    assertFalse("Expected the dropped request not to focus once shown", input.isFocused)
  }

  @Test fun theKeyboardWaitsForWindowFocus() {
    val input = HybridTextInput.create(false)
    root.addView(input.nativeState.view)
    controller.windowFocusChanged(false)
    idle()
    resetKeyboard(input)
    assertTrue("focus() on attached input without window focus", input.focus())
    idle()
    assertTrue("Expected input focused", input.isFocused)
    assertFalse("Expected no keyboard while the window lacks focus", keyboardShown(input))
    controller.windowFocusChanged(true)
    idle()
    assertTrue("Expected the keyboard once the window regains focus", keyboardShown(input))
  }

  @Test fun blurCancelsAKeyboardWaitingForWindowFocus() {
    val input = HybridTextInput.create(false)
    root.addView(input.nativeState.view)
    controller.windowFocusChanged(false)
    idle()
    assertTrue("focus() on attached input without window focus", input.focus())
    idle()
    assertTrue("blur() should leave the input unfocused", input.blur())
    resetKeyboard(input)
    controller.windowFocusChanged(true)
    idle()
    assertFalse("Expected no keyboard after blur", keyboardShown(input))
  }
}
