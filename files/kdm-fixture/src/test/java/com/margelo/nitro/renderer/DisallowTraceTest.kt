package com.margelo.nitro.renderer

import android.content.Context
import android.os.SystemClock
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import android.view.ViewGroup
import android.widget.FrameLayout
import org.junit.Assert.assertEquals
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

class Spy(context: Context, private val log: MutableList<String>) : FrameLayout(context) {
  override fun requestDisallowInterceptTouchEvent(disallowIntercept: Boolean) {
    log.add("spyParent.requestDisallow($disallowIntercept)")
    super.requestDisallowInterceptTouchEvent(disallowIntercept)
  }
}

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class DisallowTraceTest {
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

  private fun claimingChild(claimOnDown: Boolean) = object : View(context) {
    override fun onTouchEvent(event: MotionEvent): Boolean {
      log.add("child.onTouchEvent(${MotionEvent.actionToString(event.actionMasked)})")
      val claim = event.actionMasked == MotionEvent.ACTION_MOVE || (claimOnDown && event.actionMasked == MotionEvent.ACTION_DOWN)
      if (claim) parent.requestDisallowInterceptTouchEvent(true)
      return true
    }
  }

  private fun run(name: String, claimOnDown: Boolean, dispatchOnSpy: Boolean): Int {
    val content = claimingChild(claimOnDown)
    val view = NitroScrollView(context)
    view.addView(content, ViewGroup.LayoutParams(100, 300))
    view.keyboardDismissMode = KeyboardDismissMode.ON_DRAG
    val spy = Spy(context, log)
    spy.addView(view, FrameLayout.LayoutParams(100, 400))
    spy.measure(
      View.MeasureSpec.makeMeasureSpec(100, View.MeasureSpec.EXACTLY),
      View.MeasureSpec.makeMeasureSpec(400, View.MeasureSpec.EXACTLY),
    )
    spy.layout(0, 0, 100, 400)
    val target: View = if (dispatchOnSpy) spy else view
    val p1 = content.parent as View
    println("TRACE[$name] slop=${ViewConfiguration.get(context).scaledTouchSlop} contentParent=${p1.javaClass.name} grandParent=${p1.parent?.javaClass?.name} content=${content.top}..${content.bottom} hs=${p1.top}..${p1.bottom} scroll=${view.top}..${view.bottom} canScroll=${view.canScrollVertically(1)}/${view.canScrollVertically(-1)}")
    downTime = SystemClock.uptimeMillis()
    log.add("-> DOWN")
    val downHandled = target.dispatchTouchEvent(event(MotionEvent.ACTION_DOWN, 50f, 200f))
    log.add("DOWN handled=$downHandled")
    for (step in 1..5) {
      log.add("-> MOVE$step dy=${-20 * step}")
      target.dispatchTouchEvent(event(MotionEvent.ACTION_MOVE, 50f, 200f - 20f * step))
      log.add("after MOVE$step dismiss=${dismissal.calls.size} scrollY=${view.scrollY}")
    }
    target.dispatchTouchEvent(event(MotionEvent.ACTION_UP, 50f, 100f))
    log.forEach { println("TRACE[$name] $it") }
    return dismissal.calls.size
  }

  @Test
  fun childClaimsOnFirstMove_directDispatch() {
    assertEquals(0, run("moveDirect", claimOnDown = false, dispatchOnSpy = false))
  }

  @Test
  fun childClaimsOnFirstMove_viaParent() {
    assertEquals(0, run("moveViaParent", claimOnDown = false, dispatchOnSpy = true))
  }

  @Test
  fun childClaimsOnDown_viaParent() {
    assertEquals(0, run("downViaParent", claimOnDown = true, dispatchOnSpy = true))
  }
}
