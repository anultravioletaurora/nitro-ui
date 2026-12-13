package com.margelo.nitro.renderer

import android.graphics.Bitmap
import android.graphics.Rect
import android.os.Looper
import android.view.View
import android.view.ViewGroup
import android.view.ViewTreeObserver
import android.widget.FrameLayout
import androidx.fragment.app.FragmentActivity
import com.margelo.nitro.core.Promise
import com.margelo.nitro.core.RuntimeResources
import com.margelo.nitro.navigation.ShadowLayoutNode
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.annotation.LooperMode

private class CountingLoader : HybridImageLoaderSpec() {
  var requests = 0
  var drops = 0
  override fun loadImage(): Promise<HybridImageSpec> = throw UnsupportedOperationException("not used")
  override fun requestImage(forView: HybridImageViewSpec) { requests++ }
  override fun dropImage(forView: HybridImageViewSpec) { drops++ }
}

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], shadows = [ShadowLayoutNode::class])
@LooperMode(LooperMode.Mode.PAUSED)
class ImageVisibilityProbeTest {
  private val controller = Robolectric.buildActivity(FragmentActivity::class.java)
  private val activity = controller.get()
  private lateinit var root: FrameLayout
  private lateinit var container: HybridView
  private lateinit var image: HybridImageView
  private var windowFix = "none-needed"
  private val bitmap by lazy { HybridImage(Bitmap.createBitmap(16, 16, Bitmap.Config.ARGB_8888)) }

  @Before fun attachHost() {
    activity.setTheme(com.google.android.material.R.style.Theme_Material3_DayNight_NoActionBar)
    controller.setup()
    root = FrameLayout(activity)
    activity.setContentView(root)
    AndroidHost.attach(activity) {}
    RuntimeResources.setActive(true)
    idle()
    ensureWindowVisible()
    container = HybridView(ViewState(NitroViewGroup(AndroidHost.context)))
    root.addView(container.nativeState.view, FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT))
    image = HybridImageView.constructor()
    container.appendChild(image)
    container.setFrame(Frame(0.0, 0.0, 200.0, 200.0))
    image.setFrame(Frame(0.0, 0.0, 100.0, 100.0))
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

  // Robolectric reported windowVisibility=GONE for the attached content view in the previous run.
  private fun ensureWindowVisible() {
    val decor = activity.window.decorView
    if (decor.windowVisibility == View.VISIBLE) return
    windowFix = "dispatchAppVisibility"
    try {
      val vri = View::class.java.getDeclaredMethod("getViewRootImpl").apply { isAccessible = true }.invoke(decor)
      if (vri != null) {
        vri.javaClass.getDeclaredMethod("dispatchAppVisibility", Boolean::class.javaPrimitiveType).apply { isAccessible = true }.invoke(vri, true)
        idle()
      }
    } catch (e: Throwable) {
      windowFix = "dispatchAppVisibility-failed(${e.javaClass.simpleName})"
    }
    if (decor.windowVisibility == View.VISIBLE) return
    windowFix += "+attachInfo"
    val ai = View::class.java.getDeclaredField("mAttachInfo").apply { isAccessible = true }.get(decor)
    ai.javaClass.getDeclaredField("mWindowVisibility").apply { isAccessible = true }.setInt(ai, View.VISIBLE)
    decor.dispatchWindowVisibilityChanged(View.VISIBLE)
    idle()
  }

  private fun loader(value: HybridImageLoaderSpec) = Variant_HybridImageSpec_HybridImageLoaderSpec.Second(value)
  private fun still() = Variant_HybridImageSpec_HybridImageLoaderSpec.First(bitmap)

  private fun show(source: Variant_HybridImageSpec_HybridImageLoaderSpec?) {
    image.image = source
    image.afterUpdate()
    idle()
  }

  private fun field(target: Any, cls: Class<*>, name: String): Any? =
    try { cls.getDeclaredField(name).apply { isAccessible = true }.get(target) } catch (e: Throwable) { "?" }

  private fun state(): String {
    val view = image.nativeState.view
    val rect = Rect()
    val gvr = view.getGlobalVisibleRect(rect)
    return "fix=$windowFix attached=${view.isAttachedToWindow} shown=${view.isShown} windowVis=${view.windowVisibility} w=${view.width} h=${view.height} gvr=$gvr rect=$rect viewVisible=${field(view, view.javaClass, "visible")} hybridVisible=${field(image, HybridImageView::class.java, "visible")}"
  }

  private fun assertShown() {
    val view = image.nativeState.view
    val rect = Rect()
    val onScreen = view.isAttachedToWindow && view.isShown && view.windowVisibility == View.VISIBLE && view.width > 0 && view.getGlobalVisibleRect(rect)
    assertTrue("HARNESS: image view not on screen: ${state()}", onScreen)
  }

  private fun registrations(name: String): Int {
    val view = image.nativeState.view
    val observer = view.viewTreeObserver
    val field = ViewTreeObserver::class.java.getDeclaredField(name).apply { isAccessible = true }
    val array = field.get(observer) ?: return 0
    val data = array.javaClass.getDeclaredField("mData").apply { isAccessible = true }
    val list = data.get(array) as List<*>
    return list.count { it === view }
  }
  private fun scrollListeners() = registrations("mOnScrollChangedListeners")
  private fun layoutListeners() = registrations("mOnGlobalLayoutListeners")

  private fun firstRequest(l: CountingLoader) {
    show(loader(l))
    assertEquals("HARNESS?: first loader requests [${state()}]", 1, l.requests)
  }

  @Test fun loaderThenBitmapThenLoaderRequestsTheNewLoader() {
    assertShown()
    val first = CountingLoader()
    val second = CountingLoader()
    firstRequest(first)
    show(still())
    assertEquals("first loader drops after switching to bitmap", 1, first.drops)
    show(loader(second))
    assertEquals("second loader requests after loader -> bitmap -> loader [${state()}]", 1, second.requests)
  }

  @Test fun aBitmapViewRegistersNoTreeListeners() {
    assertShown()
    show(still())
    assertEquals("bitmap: scroll listeners", 0, scrollListeners())
    assertEquals("bitmap: layout listeners", 0, layoutListeners())
    show(loader(CountingLoader()))
    assertEquals("loader: scroll listeners", 1, scrollListeners())
    assertEquals("loader: layout listeners", 1, layoutListeners())
    show(still())
    assertEquals("bitmap again: scroll listeners", 0, scrollListeners())
    assertEquals("bitmap again: layout listeners", 0, layoutListeners())
  }

  @Test fun repeatedTransitionsAndReattachKeepOneRegistration() {
    assertShown()
    repeat(3) {
      show(loader(CountingLoader()))
      show(still())
    }
    val a = CountingLoader()
    firstRequest(a)
    val b = CountingLoader()
    show(loader(b))
    assertEquals("loader -> loader requests the new loader", 1, b.requests)
    assertEquals("scroll listeners after cycles", 1, scrollListeners())
    assertEquals("layout listeners after cycles", 1, layoutListeners())
    root.removeView(container.nativeState.view)
    idle()
    assertEquals("detach drops", 1, b.drops)
    root.addView(container.nativeState.view, FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT))
    idle()
    assertShown()
    assertEquals("scroll listeners after reattach", 1, scrollListeners())
    assertEquals("layout listeners after reattach", 1, layoutListeners())
    assertEquals("reattach requests again", 2, b.requests)
  }

  @Test fun aLateGlobalLayoutCallbackDoesNotHideTheNextLoadersVisibility() {
    assertShown()
    var armed = false
    var switched = false
    val switcher = ViewTreeObserver.OnGlobalLayoutListener {
      if (armed && !switched) {
        switched = true
        image.image = still()
        image.afterUpdate()
      }
    }
    root.viewTreeObserver.addOnGlobalLayoutListener(switcher)
    val first = CountingLoader()
    firstRequest(first)
    armed = true
    root.requestLayout()
    idle()
    assertTrue("HARNESS: switcher did not run during a global layout dispatch", switched)
    root.viewTreeObserver.removeOnGlobalLayoutListener(switcher)
    val second = CountingLoader()
    show(loader(second))
    assertEquals("second loader requests after a late callback from the removed listener [${state()}]", 1, second.requests)
  }
}
