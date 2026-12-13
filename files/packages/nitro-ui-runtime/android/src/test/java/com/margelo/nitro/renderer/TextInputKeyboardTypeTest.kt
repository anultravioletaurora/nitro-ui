package com.margelo.nitro.renderer

import android.content.ClipData
import android.content.ClipboardManager
import android.text.InputType
import android.view.KeyEvent
import android.widget.EditText
import android.widget.FrameLayout
import androidx.fragment.app.FragmentActivity
import com.margelo.nitro.core.RuntimeResources
import com.margelo.nitro.navigation.ShadowLayoutNode
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.LooperMode

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], shadows = [ShadowLayoutNode::class])
@LooperMode(LooperMode.Mode.PAUSED)
class TextInputKeyboardTypeTest {
  private val controller = Robolectric.buildActivity(FragmentActivity::class.java)
  private val activity = controller.get()
  private val root = FrameLayout(activity)

  @Before fun attachHost() {
    activity.setTheme(com.google.android.material.R.style.Theme_Material3_DayNight_NoActionBar)
    controller.setup()
    activity.setContentView(root)
    AndroidHost.attach(activity) {}
    RuntimeResources.setActive(true)
  }

  @After fun detachHost() {
    controller.pause()
    controller.stop()
    controller.destroy()
    AndroidHost.detach(activity, preserve = false)
    RuntimeResources.close()
  }

  private fun mount(multiline: Boolean): Pair<HybridTextInput, EditText> {
    val input = HybridTextInput.create(multiline)
    root.addView(input.nativeState.view)
    input.setFrame(Frame(0.0, 0.0, 300.0, if (multiline) 120.0 else 44.0))
    return input to (input.nativeState.view as EditText)
  }

  private val text = InputType.TYPE_CLASS_TEXT
  private val ml = InputType.TYPE_TEXT_FLAG_MULTI_LINE
  private val expected = mapOf(
    KeyboardType.DEFAULT to text,
    KeyboardType.NUMBERPAD to InputType.TYPE_CLASS_NUMBER,
    KeyboardType.DECIMALPAD to (InputType.TYPE_CLASS_NUMBER or InputType.TYPE_NUMBER_FLAG_DECIMAL),
    KeyboardType.EMAILADDRESS to (text or InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS),
    KeyboardType.PHONEPAD to InputType.TYPE_CLASS_PHONE,
    KeyboardType.URL to (text or InputType.TYPE_TEXT_VARIATION_URI),
  )

  @Test fun singleLineFieldMapsEveryKeyboardTypeAndStaysSingleLine() {
    val (input, editor) = mount(false)
    input.setText("abc")
    for ((type, inputType) in expected) {
      input.keyboardType = type
      assertEquals("inputType for $type", inputType, editor.inputType)
      assertTrue("single-line field stays single-line for $type", editor.isSingleLine)
      assertEquals("text kept for $type", "abc", input.text)
    }
  }

  @Test fun multilineFieldMapsEveryKeyboardType() {
    val (input, editor) = mount(true)
    for ((type, base) in expected) {
      input.keyboardType = type
      val textual = type == KeyboardType.DEFAULT || type == KeyboardType.EMAILADDRESS || type == KeyboardType.URL
      val want = if (textual) base or ml else base
      assertEquals("multiline inputType for $type", want, editor.inputType)
      assertEquals("multiline isSingleLine for $type", !textual, editor.isSingleLine)
    }
    input.keyboardType = KeyboardType.DEFAULT
    assertEquals(text or ml, editor.inputType)
    assertFalse("multiline field is multiline again", editor.isSingleLine)
    assertEquals(Int.MAX_VALUE, editor.maxLines)
  }

  @Test fun multilineTextWithNewlineSurvivesNumberPadRoundTrip() {
    val (input, _) = mount(true)
    input.setText("12\n34")
    input.keyboardType = KeyboardType.NUMBERPAD
    assertEquals("12\n34", input.text)
    input.keyboardType = KeyboardType.DEFAULT
    assertEquals("12\n34", input.text)
  }

  @Test fun singleLineCaretStaysWhenKeyboardTypeChanges() {
    val (input, editor) = mount(false)
    editor.requestFocus()
    input.setText("12345")
    editor.setSelection(5)
    input.keyboardType = KeyboardType.NUMBERPAD
    assertEquals(TextRange(5.0, 5.0), input.selectedTextRange)
  }

  @Test fun multilineCaretStaysWhenKeyboardTypeChanges() {
    val (input, editor) = mount(true)
    editor.requestFocus()
    input.setText("12345")
    editor.setSelection(5)
    input.keyboardType = KeyboardType.NUMBERPAD
    assertEquals("caret after switching multiline field to numberPad", TextRange(5.0, 5.0), input.selectedTextRange)
    editor.setSelection(3)
    input.keyboardType = KeyboardType.DEFAULT
    assertEquals("caret after switching back to default", TextRange(3.0, 3.0), input.selectedTextRange)
  }

  private fun press(editor: EditText, code: Int) {
    editor.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, code))
    editor.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_UP, code))
  }

  @Test fun controlHardwareKeysTypeIntoDefaultField() {
    val (input, editor) = mount(false)
    editor.requestFocus()
    press(editor, KeyEvent.KEYCODE_A)
    press(editor, KeyEvent.KEYCODE_1)
    assertEquals("a1", input.text)
  }

  @Test fun docsClaimHardwareKeyboardCanEnterLettersInNumberPadField() {
    val (input, editor) = mount(false)
    input.keyboardType = KeyboardType.NUMBERPAD
    editor.requestFocus()
    press(editor, KeyEvent.KEYCODE_A)
    press(editor, KeyEvent.KEYCODE_1)
    assertEquals("hardware keys into numberPad field (keyListener=${editor.keyListener})", "a1", input.text)
  }

  @Test fun controlEditableInsertIntoDefaultField() {
    val (input, editor) = mount(false)
    editor.requestFocus()
    editor.text.insert(0, "a1")
    assertEquals("a1", input.text)
  }

  @Test fun docsClaimPastedLettersAreKeptInNumberPadField() {
    val (input, editor) = mount(false)
    input.keyboardType = KeyboardType.NUMBERPAD
    editor.requestFocus()
    editor.text.insert(0, "a1")
    assertEquals("editable insert (paste/IME path) into numberPad field, filters=${editor.filters.map { it.javaClass.simpleName }}", "a1", input.text)
  }

  @Test fun clipboardPasteOfLettersIntoNumberPadField() {
    val (input, editor) = mount(false)
    input.keyboardType = KeyboardType.NUMBERPAD
    editor.requestFocus()
    val clipboard = activity.getSystemService(ClipboardManager::class.java)
    clipboard.setPrimaryClip(ClipData.newPlainText("year", "a1"))
    editor.setSelection(0)
    val handled = editor.onTextContextMenuItem(android.R.id.paste)
    assertEquals("clipboard paste into numberPad field (handled=$handled)", "a1", input.text)
  }

  @Test fun programmaticSetTextKeepsLettersInNumberPadField() {
    val (input, _) = mount(false)
    input.keyboardType = KeyboardType.NUMBERPAD
    input.setText("a1")
    assertEquals("setText on numberPad field", "a1", input.text)
  }
}
