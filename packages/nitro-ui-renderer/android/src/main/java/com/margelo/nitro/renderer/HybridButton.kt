package com.margelo.nitro.renderer

import android.content.Context
import android.content.res.ColorStateList
import android.graphics.Color
import android.util.TypedValue
import android.view.ContextThemeWrapper
import android.view.MotionEvent
import android.view.View
import androidx.core.graphics.ColorUtils
import com.google.android.material.button.MaterialButton
import com.google.android.material.color.MaterialColors
import com.margelo.nitro.core.Callback
import com.margelo.nitro.core.callOnUI
import kotlin.math.roundToInt

class HybridButton
private constructor(private val control: ButtonView, override val nativeState: ViewState) :
  HybridButtonSpec(), NativeView, ViewOperations by nativeState {
  private val listeners = mutableSetOf<Callback<() -> Unit>>()

  init {
    nativeState.bind(this)
    control.setOnClickListener {
      val current = listeners.toList()
      for (listener in current) listener.callOnUI()
    }
    applyStyle()
    applySize()
  }

  override var title: String? = null
    set(value) {
      if (field == value) return
      field = value
      control.text = value ?: ""
      nativeState.layoutNode.markDirty()
    }

  override var buttonStyle: ButtonStyle = ButtonStyle.PLAIN
    set(value) {
      if (field == value) return
      field = value
      applyStyle()
    }

  override var controlSize: ButtonControlSize = ButtonControlSize.REGULAR
    set(value) {
      if (field == value) return
      field = value
      applySize()
      nativeState.layoutNode.markDirty()
    }

  override var isEnabled: Boolean
    get() = control.isEnabled
    set(value) {
      control.isEnabled = value
      // A disabled view that is still clickable consumes touches; this lets them reach the parent.
      control.isClickable = value
    }

  override fun addOnPressListener(listener: Callback<() -> Unit>): ListenerSubscription {
    listeners.add(listener)
    val remove: Callback<() -> Unit> =
      Callback.native {
        listeners.remove(listener)
        Unit
      }
    return ListenerSubscription(remove)
  }

  /** Maps the style to a Material button: text, tonal, outlined or filled. */
  private fun applyStyle() {
    val primary = color(com.google.android.material.R.attr.colorPrimary)
    when (buttonStyle) {
      ButtonStyle.FILLED,
      ButtonStyle.PROMINENTGLASS -> {
        container(primary)
        text(color(com.google.android.material.R.attr.colorOnPrimary))
        control.strokeWidth = 0
      }
      ButtonStyle.GRAY,
      ButtonStyle.GLASS -> {
        container(color(com.google.android.material.R.attr.colorSecondaryContainer))
        text(color(com.google.android.material.R.attr.colorOnSecondaryContainer))
        control.strokeWidth = 0
      }
      ButtonStyle.TINTED -> {
        container(color(com.google.android.material.R.attr.colorPrimaryContainer))
        text(color(com.google.android.material.R.attr.colorOnPrimaryContainer))
        control.strokeWidth = 0
      }
      ButtonStyle.BORDERED -> {
        control.backgroundTintList = ColorStateList.valueOf(Color.TRANSPARENT)
        text(primary)
        control.strokeColor = ColorStateList.valueOf(color(com.google.android.material.R.attr.colorOutline))
        control.strokeWidth = pixels(1f).roundToInt()
      }
      ButtonStyle.PLAIN -> {
        control.backgroundTintList = ColorStateList.valueOf(Color.TRANSPARENT)
        text(primary)
        control.strokeWidth = 0
      }
    }
  }

  private fun applySize() {
    val (textSize, height) = when (controlSize) {
      ButtonControlSize.MINI -> 11f to 24f
      ButtonControlSize.SMALL -> 12f to 32f
      ButtonControlSize.REGULAR -> 14f to 40f
      ButtonControlSize.LARGE -> 16f to 52f
    }
    control.setTextSize(TypedValue.COMPLEX_UNIT_SP, textSize)
    control.minHeight = pixels(height).roundToInt()
    control.minimumHeight = control.minHeight
  }

  /** Sets the container color, keeping Material's disabled color: 12% onSurface. */
  private fun container(enabled: Int) {
    val onSurface = color(com.google.android.material.R.attr.colorOnSurface)
    val disabled = ColorUtils.setAlphaComponent(onSurface, (0.12f * 255).roundToInt())
    control.backgroundTintList = ColorStateList(states, intArrayOf(disabled, enabled))
  }

  /** Sets the text color, keeping Material's disabled color: 38% onSurface. */
  private fun text(enabled: Int) {
    val onSurface = color(com.google.android.material.R.attr.colorOnSurface)
    val disabled = ColorUtils.setAlphaComponent(onSurface, (0.38f * 255).roundToInt())
    control.setTextColor(ColorStateList(states, intArrayOf(disabled, enabled)))
  }

  private fun color(attribute: Int) = MaterialColors.getColor(control, attribute)

  private fun pixels(dp: Float) =
    TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, dp, control.resources.displayMetrics)

  companion object : HybridButtonSpec.Companion {
    private val states = arrayOf(intArrayOf(-android.R.attr.state_enabled), intArrayOf())

    override fun constructor(): HybridButton {
      // MaterialButton requires a Material 3 theme, which the host app may not use.
      val theme = com.google.android.material.R.style.Theme_Material3_DayNight_NoActionBar
      val context = ContextThemeWrapper(AndroidHost.context, theme)
      val control = ButtonView(context)
      control.isAllCaps = false
      control.insetTop = 0
      control.insetBottom = 0
      control.minWidth = 0
      control.minimumWidth = 0
      // Flat like the iOS configurations; MaterialButton's default style raises it.
      control.stateListAnimator = null
      control.elevation = 0f
      val state = ViewState(control, measure(control))
      return HybridButton(control, state)
    }

    private fun measure(control: MaterialButton) =
      LayoutNode.Measure { width, widthMode, height, heightMode ->
        val unspecified = View.MeasureSpec.makeMeasureSpec(0, View.MeasureSpec.UNSPECIFIED)
        control.measure(unspecified, unspecified)
        val density = control.resources.displayMetrics.density
        val measuredWidth = if (widthMode == EXACTLY) width else control.measuredWidth / density
        val measuredHeight = if (heightMode == EXACTLY) height else control.measuredHeight / density
        val widthBits = measuredWidth.toRawBits().toLong()
        val heightBits = measuredHeight.toRawBits().toLong() and 0xffffffffL
        (widthBits shl 32) or heightBits
      }

    // Layout measure mode 1 is exactly. Without an exact size the button keeps its natural size.
    private const val EXACTLY = 1
  }
}

/** A Material button the gesture system can observe. Disabled, touches pass through. */
private class ButtonView(context: Context) : MaterialButton(context), GestureHost {
  override var observeTouch: ((MotionEvent) -> Unit)? = null

  override fun dispatchTouchEvent(event: MotionEvent): Boolean {
    if (!isEnabled) return false
    observeTouch?.invoke(event)
    val handled = super.dispatchTouchEvent(event)
    return handled || observeTouch != null
  }
}
