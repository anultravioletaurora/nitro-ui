package com.margelo.nitro.renderer

import android.content.Context
import android.graphics.Rect
import android.view.MotionEvent
import android.view.View
import android.view.View.MeasureSpec
import android.view.ViewGroup
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class NitroScrollViewKeyboardDismissTest {
  private lateinit var view: NitroScrollView
  private lateinit var child: View
  private var time = 0L

  private fun make(contentHeight: Int, mode: KeyboardDismissMode = KeyboardDismissMode.ON_DRAG) {
    DismissRecorder.count = 0
    val context = ApplicationProvider.getApplicationContext<Context>()
    view = NitroScrollView(context)
    view.keyboardDismissMode = mode
    child = View(context)
    view.addView(child, ViewGroup.LayoutParams(500, contentHeight))
    view.measure(
      MeasureSpec.makeMeasureSpec(500, MeasureSpec.EXACTLY),
      MeasureSpec.makeMeasureSpec(1000, MeasureSpec.EXACTLY),
    )
    view.layout(0, 0, 500, 1000)
  }

  private fun touch(action: Int, x: Float, y: Float) {
    val event = MotionEvent.obtain(0L, time, action, x, y, 0)
    time += 16
    view.dispatchTouchEvent(event)
    event.recycle()
  }

  private fun drag() {
    touch(MotionEvent.ACTION_DOWN, 250f, 800f)
    for (i in 1..5) touch(MotionEvent.ACTION_MOVE, 250f, 800f - i * 40f)
  }

  @Test
  fun onDragDismissesOncePerDragAndNotAfterLift() {
    make(3000)
    drag()
    assertTrue("drag should scroll, scrollY=${view.scrollY}", view.scrollY > 0)
    assertEquals("dismissals after first drag", 1, DismissRecorder.count)
    touch(MotionEvent.ACTION_UP, 250f, 600f)
    view.scrollTo(0, view.scrollY + 300)
    assertEquals("dismissals after fling-like scroll with no finger", 1, DismissRecorder.count)
    drag()
    assertEquals("dismissals after a second drag", 2, DismissRecorder.count)
  }

  @Test
  fun noneModeNeverDismisses() {
    make(3000, KeyboardDismissMode.NONE)
    drag()
    assertTrue(view.scrollY > 0)
    assertEquals(0, DismissRecorder.count)
  }

  @Test
  fun codeScrollWithoutFingerDoesNotDismiss() {
    make(3000)
    view.scrollTo(0, 400)
    assertEquals(0, DismissRecorder.count)
  }

  @Test
  fun fittingContentDragDismissesButTapDoesNot() {
    make(500)
    touch(MotionEvent.ACTION_DOWN, 250f, 300f)
    touch(MotionEvent.ACTION_UP, 250f, 300f)
    assertEquals("tap", 0, DismissRecorder.count)
    touch(MotionEvent.ACTION_DOWN, 250f, 300f)
    touch(MotionEvent.ACTION_MOVE, 250f, 340f)
    touch(MotionEvent.ACTION_MOVE, 250f, 380f)
    assertEquals("fitting drag", 1, DismissRecorder.count)
    assertEquals(0, view.scrollY)
  }

  // EditText reveals its cursor or selection through requestRectangleOnScreen, e.g. during a long-press selection.
  @Test
  fun childRevealScrollWhileFingerRestsDoesNotDismiss() {
    make(3000)
    touch(MotionEvent.ACTION_DOWN, 250f, 500f)
    child.requestRectangleOnScreen(Rect(0, 2000, 100, 2100), true)
    assertTrue("precondition: reveal should scroll, scrollY=${view.scrollY}", view.scrollY > 0)
    assertEquals("dismissals from a child reveal scroll while a finger rests (no drag)", 0, DismissRecorder.count)
  }

  @Test
  fun codeScrollWhileFingerRestsDoesNotDismiss() {
    make(3000)
    touch(MotionEvent.ACTION_DOWN, 250f, 500f)
    view.scrollTo(0, 400)
    assertEquals("dismissals from scrollTo while a finger rests (no drag)", 0, DismissRecorder.count)
  }
}
