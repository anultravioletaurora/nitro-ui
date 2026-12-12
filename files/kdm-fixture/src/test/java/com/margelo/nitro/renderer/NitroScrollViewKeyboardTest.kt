package com.margelo.nitro.renderer

import android.os.SystemClock
import android.view.MotionEvent
import android.view.View
import android.view.ViewGroup
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class NitroScrollViewKeyboardTest {
  private lateinit var dismissal: KeyboardDismissal
  private val context get() = RuntimeEnvironment.getApplication()
  private var downTime = 0L

  @Before
  fun setUp() {
    dismissal = KeyboardDismissal()
    AndroidHost.keyboardDismissal = dismissal
  }

  private fun layout(view: View, height: Int) {
    view.measure(
      View.MeasureSpec.makeMeasureSpec(100, View.MeasureSpec.EXACTLY),
      View.MeasureSpec.makeMeasureSpec(height, View.MeasureSpec.EXACTLY),
    )
    view.layout(0, 0, 100, height)
  }

  private fun scrollView(contentHeight: Int, mode: KeyboardDismissMode, content: View = View(context)): NitroScrollView {
    val view = NitroScrollView(context)
    view.addView(content, ViewGroup.LayoutParams(100, contentHeight))
    view.keyboardDismissMode = mode
    layout(view, 400)
    return view
  }

  private fun event(action: Int, x: Float, y: Float) =
    MotionEvent.obtain(downTime, SystemClock.uptimeMillis(), action, x, y, 0)

  private fun drag(view: View, dx: Float, dy: Float, lift: Boolean = true) {
    downTime = SystemClock.uptimeMillis()
    view.dispatchTouchEvent(event(MotionEvent.ACTION_DOWN, 50f, 200f))
    for (step in 1..5) {
      view.dispatchTouchEvent(event(MotionEvent.ACTION_MOVE, 50f + dx * step / 5, 200f + dy * step / 5))
    }
    if (lift) view.dispatchTouchEvent(event(MotionEvent.ACTION_UP, 50f + dx, 200f + dy))
  }

  private fun twoPointers(action: Int, y0: Float): MotionEvent {
    val props = arrayOf(
      MotionEvent.PointerProperties().apply { id = 0; toolType = MotionEvent.TOOL_TYPE_FINGER },
      MotionEvent.PointerProperties().apply { id = 1; toolType = MotionEvent.TOOL_TYPE_FINGER },
    )
    val coords = arrayOf(
      MotionEvent.PointerCoords().apply { x = 50f; y = y0 },
      MotionEvent.PointerCoords().apply { x = 70f; y = 250f },
    )
    return MotionEvent.obtain(downTime, SystemClock.uptimeMillis(), action, 2, props, coords, 0, 0, 1f, 1f, 0, 0, 0, 0)
  }

  @Test
  fun scrollableUnhandledContent_onDrag_dismissesOncePerTouch() {
    val view = scrollView(2000, KeyboardDismissMode.ON_DRAG)
    drag(view, 0f, -150f)
    assertTrue("drag should scroll, scrollY=${view.scrollY}", view.scrollY > 0)
    assertEquals(listOf(true to false), dismissal.calls)
    drag(view, 0f, -150f)
    assertEquals("second touch dismisses again", 2, dismissal.calls.size)
  }

  @Test
  fun scrollableClickableContent_onDrag_dismissesOnce() {
    val content = View(context).apply { isClickable = true }
    val view = scrollView(2000, KeyboardDismissMode.ON_DRAG, content)
    drag(view, 0f, -150f)
    assertTrue("drag should scroll, scrollY=${view.scrollY}", view.scrollY > 0)
    assertEquals(1, dismissal.calls.size)
  }

  @Test
  fun noneAndInteractive_doNotDismiss() {
    drag(scrollView(2000, KeyboardDismissMode.NONE), 0f, -150f)
    drag(scrollView(2000, KeyboardDismissMode.INTERACTIVE), 0f, -150f)
    drag(scrollView(300, KeyboardDismissMode.NONE), 0f, -100f)
    assertEquals(0, dismissal.calls.size)
  }

  @Test
  fun programmaticScroll_withoutFinger_doesNotDismiss() {
    val view = scrollView(2000, KeyboardDismissMode.ON_DRAG)
    view.scrollTo(0, 300)
    assertEquals(300, view.scrollY)
    assertEquals(0, dismissal.calls.size)
  }

  @Test
  fun scrollAfterLift_doesNotDismiss() {
    val view = scrollView(2000, KeyboardDismissMode.ON_DRAG)
    drag(view, 0f, 0f) // a tap
    view.scrollTo(0, 500) // stands in for a fling or reveal-scroll after the finger lifts
    assertEquals(0, dismissal.calls.size)
  }

  @Test
  fun fittingContent_verticalDrag_dismisses() {
    val view = scrollView(300, KeyboardDismissMode.ON_DRAG)
    drag(view, 0f, -100f)
    assertEquals(0, view.scrollY)
    assertEquals(1, dismissal.calls.size)
  }

  @Test
  fun fittingContent_sidewaysDrag_doesNotDismiss() {
    val view = scrollView(300, KeyboardDismissMode.ON_DRAG)
    drag(view, -100f, -10f)
    assertEquals(0, dismissal.calls.size)
  }

  @Test
  fun fittingContent_childDisallowsIntercept_doesNotDismiss() {
    val content = object : View(context) {
      override fun onTouchEvent(event: MotionEvent): Boolean {
        if (event.actionMasked == MotionEvent.ACTION_MOVE) parent.requestDisallowInterceptTouchEvent(true)
        return true
      }
    }
    val view = scrollView(300, KeyboardDismissMode.ON_DRAG, content)
    drag(view, 0f, -100f)
    assertEquals(0, dismissal.calls.size)
  }

  @Test
  fun fittingContent_secondPointer_doesNotDismiss() {
    val view = scrollView(300, KeyboardDismissMode.ON_DRAG)
    downTime = SystemClock.uptimeMillis()
    view.dispatchTouchEvent(event(MotionEvent.ACTION_DOWN, 50f, 200f))
    view.dispatchTouchEvent(twoPointers(MotionEvent.ACTION_POINTER_DOWN or (1 shl MotionEvent.ACTION_POINTER_INDEX_SHIFT), 200f))
    for (step in 1..5) view.dispatchTouchEvent(twoPointers(MotionEvent.ACTION_MOVE, 200f - 20f * step))
    assertEquals(0, dismissal.calls.size)
  }

  @Test
  fun nestedFittingInsideScrolling_dismissesOnce() {
    val inner = NitroScrollView(context)
    inner.addView(View(context), ViewGroup.LayoutParams(100, 300))
    inner.keyboardDismissMode = KeyboardDismissMode.ON_DRAG
    val outer = NitroScrollView(context)
    outer.addView(inner, ViewGroup.LayoutParams(100, 2000))
    outer.keyboardDismissMode = KeyboardDismissMode.ON_DRAG
    layout(outer, 400)
    drag(outer, 0f, -150f)
    assertTrue("outer should scroll, scrollY=${outer.scrollY}", outer.scrollY > 0)
    assertEquals(1, dismissal.calls.size)
  }

  @Test
  fun observe_programmaticScrollWhileFingerRests() {
    val view = scrollView(2000, KeyboardDismissMode.ON_DRAG)
    downTime = SystemClock.uptimeMillis()
    view.dispatchTouchEvent(event(MotionEvent.ACTION_DOWN, 50f, 200f))
    view.scrollTo(0, 300)
    println("OBSERVE programmatic scroll while finger rests (no move): dismiss calls=${dismissal.calls.size}")
    view.dispatchTouchEvent(event(MotionEvent.ACTION_UP, 50f, 200f))
  }
}
