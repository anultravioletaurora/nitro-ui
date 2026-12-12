package com.margelo.nitro.renderer

import android.os.SystemClock
import android.view.MotionEvent
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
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
class ChildClaimTest {
  private lateinit var dismissal: KeyboardDismissal
  private val context get() = RuntimeEnvironment.getApplication()
  private var downTime = 0L
  private val log = mutableListOf<String>()

  @Before
  fun setUp() {
    dismissal = KeyboardDismissal()
    dismissal.onDismiss = { log.add("DISMISS") }
    AndroidHost.keyboardDismissal = dismissal
    log.clear()
  }

  private fun event(action: Int, x: Float, y: Float) =
    MotionEvent.obtain(downTime, SystemClock.uptimeMillis(), action, x, y, 0)

  private class Child(context: android.content.Context, val claimOnDown: Boolean, val claimOnMove: Boolean, val log: MutableList<String>) : View(context) {
    var downs = 0
    var moves = 0
    // HorizontalScrollView measures with an UNSPECIFIED width, so set an explicit size.
    override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) = setMeasuredDimension(100, 300)
    override fun onTouchEvent(event: MotionEvent): Boolean {
      when (event.actionMasked) {
        MotionEvent.ACTION_DOWN -> { downs++; if (claimOnDown) parent.requestDisallowInterceptTouchEvent(true) }
        MotionEvent.ACTION_MOVE -> { moves++; if (claimOnMove) parent.requestDisallowInterceptTouchEvent(true) }
      }
      log.add("child ${MotionEvent.actionToString(event.actionMasked)}")
      return true
    }
  }

  private fun run(name: String, claimOnDown: Boolean, claimOnMove: Boolean): Pair<Child, Int> {
    val child = Child(context, claimOnDown, claimOnMove, log)
    val view = NitroScrollView(context)
    view.addView(child, ViewGroup.LayoutParams(100, 300))
    view.keyboardDismissMode = KeyboardDismissMode.ON_DRAG
    val root = FrameLayout(context)
    root.addView(view, FrameLayout.LayoutParams(100, 400))
    root.measure(
      View.MeasureSpec.makeMeasureSpec(100, View.MeasureSpec.EXACTLY),
      View.MeasureSpec.makeMeasureSpec(400, View.MeasureSpec.EXACTLY),
    )
    root.layout(0, 0, 100, 400)
    println("TRACE[$name] child=${child.left},${child.top}..${child.right},${child.bottom} canScroll=${view.canScrollVertically(1)}/${view.canScrollVertically(-1)}")
    downTime = SystemClock.uptimeMillis()
    root.dispatchTouchEvent(event(MotionEvent.ACTION_DOWN, 50f, 200f))
    for (step in 1..5) root.dispatchTouchEvent(event(MotionEvent.ACTION_MOVE, 50f, 200f - 20f * step))
    root.dispatchTouchEvent(event(MotionEvent.ACTION_UP, 50f, 100f))
    println("TRACE[$name] downs=${child.downs} moves=${child.moves} dismiss=${dismissal.calls.size} log=${log.joinToString("|")}")
    return child to dismissal.calls.size
  }

  private fun precondition(child: Child) {
    assertTrue("HARNESS: child did not get DOWN", child.downs == 1)
    assertTrue("HARNESS: child did not get MOVEs", child.moves >= 1)
  }

  @Test
  fun childClaimsOnFirstMove_doesNotDismiss() {
    val (child, count) = run("claimMove", claimOnDown = false, claimOnMove = true)
    precondition(child)
    assertEquals(0, count)
  }

  @Test
  fun childClaimsOnDown_doesNotDismiss() {
    val (child, count) = run("claimDown", claimOnDown = true, claimOnMove = false)
    precondition(child)
    assertEquals(0, count)
  }

  @Test
  fun control_childHandlesButDoesNotClaim_dismissesOnce() {
    val (child, count) = run("noClaim", claimOnDown = false, claimOnMove = false)
    precondition(child)
    assertEquals(1, count)
  }
}
