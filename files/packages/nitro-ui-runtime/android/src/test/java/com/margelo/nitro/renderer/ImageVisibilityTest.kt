package com.margelo.nitro.renderer

import android.graphics.Bitmap
import android.graphics.Rect
import android.os.Looper
import android.view.View
import android.widget.FrameLayout
import androidx.fragment.app.FragmentActivity
import com.margelo.nitro.core.Promise
import com.margelo.nitro.core.RuntimeResources
import com.margelo.nitro.navigation.ShadowLayoutNode
import java.time.Duration
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.annotation.LooperMode

private class RecordingLoader(private val name: String, private val log: MutableList<String>) :
  HybridImageLoaderSpec() {
  override fun loadImage(): Promise<HybridImageSpec> = throw UnsupportedOperationException("not used")
  override fun requestImage(forView: HybridImageViewSpec) { log += "$name.request" }
  override fun dropImage(forView: HybridImageViewSpec) { log += "$name.drop" }
}

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], shadows = [ShadowLayoutNode::class])
@LooperMode(LooperMode.Mode.PAUSED)
class ImageVisibilityTest {
  private val controller = Robolectric.buildActivity(FragmentActivity::class.java)
  private val activity = controller.get()
  private val root = FrameLayout(activity)
  private val log = mutableListOf<String>()
  private lateinit var hybrid: HybridImageView
  private val view: View get() = hybrid.nativeState.view
  private var harnessNote = ""

  @Before fun attachHost() {
    activity.setTheme(com.google.android.material.R.style.Theme_Material3_DayNight_NoActionBar)
    controller.setup()
    activity.setContentView(root)
    settle()
    makeWindowVisible()
    AndroidHost.attach(activity) {}
    RuntimeResources.setActive(true)
    hybrid = HybridImageView.constructor()
    hybrid.decodeSize = ImageDecodeSize.ORIGINAL
  }

  @After fun detachHost() {
    controller.pause()
    controller.stop()
    controller.destroy()
    AndroidHost.detach(activity, preserve = false)
    RuntimeResources.close()
  }

  /** Robolectric reports the window as GONE (windowVisibility 8); a real foreground app's window is VISIBLE. */
  private fun makeWindowVisible() {
    val decor = activity.window.decorView
    harnessNote = "before=${root.windowVisibility}"
    try {
      val vri = decor.parent
      vri.javaClass.getMethod("dispatchAppVisibility", Boolean::class.javaPrimitiveType).invoke(vri, true)
      settle()
    } catch (t: Throwable) {
      harnessNote += " dispatchAppVisibility failed: $t"
    }
    harnessNote += " afterAppVis=${root.windowVisibility}"
    if (root.windowVisibility != View.VISIBLE) {
      val f = View::class.java.getDeclaredField("mAttachInfo")
      f.isAccessible = true
      val info = f.get(root)
      val wv = info.javaClass.getDeclaredField("mWindowVisibility")
      wv.isAccessible = true
      wv.setInt(info, View.VISIBLE)
      decor.dispatchWindowVisibilityChanged(View.VISIBLE)
      settle()
      harnessNote += " forced=${root.windowVisibility}"
    }
  }

  private fun settle() = shadowOf(Looper.getMainLooper()).idleFor(Duration.ofMillis(100))

  private fun attach() {
    root.addView(view, FrameLayout.LayoutParams(200, 200))
    settle()
    assertEquals("harness: view should be laid out", 200, view.width)
    assertEquals("harness: window should be visible ($harnessNote)", View.VISIBLE, view.windowVisibility)
  }

  private fun detach() { root.removeView(view); settle() }

  private fun hideAndShow() {
    view.visibility = View.INVISIBLE
    settle()
    view.visibility = View.VISIBLE
    settle()
  }

  private fun show(loader: RecordingLoader) {
    hybrid.image = Variant_HybridImageSpec_HybridImageLoaderSpec.Second(loader)
    hybrid.afterUpdate()
    settle()
  }

  private fun showBitmap() {
    val bitmap = Bitmap.createBitmap(4, 4, Bitmap.Config.ARGB_8888)
    hybrid.image = Variant_HybridImageSpec_HybridImageLoaderSpec.First(HybridImage(bitmap))
    hybrid.afterUpdate()
    settle()
  }

  private fun assertLog(vararg expected: String) = assertEquals(expected.toList(), log.toList())

  @Test fun windowIsVisibleForHarness() {
    attach()
    val r = Rect()
    val gvr = view.getGlobalVisibleRect(r)
    val msg = "diag $harnessNote shown=${view.isShown} winVis=${view.windowVisibility} gvr=$gvr rect=$r"
    println(msg)
    assertTrue(msg, view.isShown && view.windowVisibility == View.VISIBLE && gvr)
  }

  @Test fun aLoaderOnAShownViewRequestsOnce() {
    attach()
    show(RecordingLoader("A", log))
    assertLog("A.request")
  }

  @Test fun hidingAndDetachingDropAndShowingRequestsAgain() {
    attach()
    show(RecordingLoader("A", log))
    hideAndShow()
    detach()
    attach()
    assertLog("A.request", "A.drop", "A.request", "A.drop", "A.request")
  }

  @Test fun aLoaderSetBeforeAttachRequestsOnAttach() {
    show(RecordingLoader("A", log))
    assertLog()
    attach()
    assertLog("A.request")
  }

  @Test fun aBitmapStopsLoaderCallbacksAndALoaderRestartsThem() {
    attach()
    show(RecordingLoader("A", log))
    showBitmap()
    assertLog("A.request", "A.drop")
    assertNotNull((view as android.widget.ImageView).drawable)
    hideAndShow()
    detach()
    attach()
    assertLog("A.request", "A.drop")
    show(RecordingLoader("B", log))
    assertLog("A.request", "A.drop", "B.request")
    view.visibility = View.INVISIBLE
    settle()
    assertLog("A.request", "A.drop", "B.request", "B.drop")
  }

  @Test fun switchingLoadersMovesTheRequest() {
    attach()
    show(RecordingLoader("A", log))
    show(RecordingLoader("B", log))
    view.visibility = View.INVISIBLE
    settle()
    assertLog("A.request", "A.drop", "B.request", "B.drop")
  }

  @Test fun swapsWhileDetachedResumeOnAttach() {
    attach()
    show(RecordingLoader("A", log))
    detach()
    showBitmap()
    show(RecordingLoader("B", log))
    assertLog("A.request", "A.drop", "A.drop")
    attach()
    assertLog("A.request", "A.drop", "A.drop", "B.request")
    hideAndShow()
    assertLog("A.request", "A.drop", "A.drop", "B.request", "B.drop", "B.request")
  }

  @Test fun aBitmapSetWhileDetachedStaysQuietAfterAttach() {
    attach()
    show(RecordingLoader("A", log))
    detach()
    showBitmap()
    attach()
    hideAndShow()
    assertLog("A.request", "A.drop", "A.drop")
  }
}
