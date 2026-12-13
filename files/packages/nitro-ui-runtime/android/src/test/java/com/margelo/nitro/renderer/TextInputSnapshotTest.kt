package com.margelo.nitro.renderer

import android.os.Looper
import android.view.KeyEvent
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputConnection
import android.widget.FrameLayout
import androidx.fragment.app.FragmentActivity
import com.margelo.nitro.core.Callback
import com.margelo.nitro.core.RuntimeResources
import com.margelo.nitro.navigation.ShadowLayoutNode
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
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
class TextInputSnapshotTest {
  private val controller = Robolectric.buildActivity(FragmentActivity::class.java)
  private val activity = controller.get()
  private val root = FrameLayout(activity)
  private lateinit var input: HybridTextInput
  private lateinit var editor: NativeTextInputView
  private val textEvents = mutableListOf<TextInputChange>()
  private val selectionEvents = mutableListOf<TextInputChange>()
  private val readsInListeners = mutableListOf<Pair<String, String>>()

  @Before fun mount() {
    activity.setTheme(com.google.android.material.R.style.Theme_Material3_DayNight_NoActionBar)
    controller.setup()
    activity.setContentView(root)
    AndroidHost.attach(activity) {}
    RuntimeResources.setActive(true)
    input = HybridTextInput.create(false)
    editor = input.nativeState.view as NativeTextInputView
    root.addView(editor, FrameLayout.LayoutParams(600, 120))
    editor.requestFocus()
    input.addOnTextChangedListener(Callback.native { change: TextInputChange ->
      textEvents += change
      readsInListeners += input.text to editor.text.toString()
    })
    input.addOnSelectionChangedListener(Callback.native { change: TextInputChange ->
      selectionEvents += change
      readsInListeners += input.text to editor.text.toString()
    })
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

  private fun connection(): InputConnection = requireNotNull(editor.onCreateInputConnection(EditorInfo()))

  private fun assertFresh(step: String) {
    idle()
    assertEquals("$step: TextInput.text must match the EditText", editor.text.toString(), input.text)
  }

  private fun assertListenerReadsFresh() {
    for ((seen, actual) in readsInListeners) assertEquals("TextInput.text read inside a listener", actual, seen)
  }

  // Each move fires a selection callback and reads the text, so the snapshot is cached.
  private fun moveCaret(vararg positions: Int) {
    for (position in positions) {
      editor.setSelection(position)
      idle()
      input.text
    }
  }

  @Test fun typingThroughTheInputConnectionAfterCaretMovesUpdatesText() {
    input.setText("hello")
    moveCaret(1, 3, 5, 2)
    val ic = connection()
    ic.commitText("X", 1)
    assertFresh("commitText")
    assertEquals("heXllo", input.text)
    assertEquals("heXllo", textEvents.last().text)
    assertEquals("heXllo", selectionEvents.last().text)
    assertEquals(TextRange(3.0, 3.0), selectionEvents.last().selectedTextRange)
    ic.deleteSurroundingText(2, 0)
    assertFresh("deleteSurroundingText")
    assertEquals("hllo", input.text)
    assertEquals("hllo", selectionEvents.last().text)
    assertListenerReadsFresh()
  }

  @Test fun directEditableChangesAfterCaretMovesUpdateText() {
    input.setText("abc")
    moveCaret(1)
    editor.text.insert(1, "Z")
    assertFresh("insert")
    assertEquals("aZbc", input.text)
    moveCaret(0, 2)
    editor.text.replace(0, 1, "Q")
    assertFresh("same-length replace")
    assertEquals("QZbc", input.text)
    moveCaret(4)
    editor.text.delete(3, 4)
    assertFresh("delete")
    assertEquals("QZb", input.text)
    editor.text.clear()
    assertFresh("clear")
    assertEquals("", input.text)
    assertListenerReadsFresh()
  }

  @Test fun aRewrittenEditAfterCaretMovesUpdatesText() {
    input.setOnBeforeTextChange(Callback.native { edit: TextInputEdit -> edit.proposedText.uppercase() })
    input.setText("ab")
    moveCaret(0, 2)
    connection().commitText("c", 1)
    assertFresh("rewritten commit")
    assertEquals("ABC", input.text)
    assertEquals("ABC", textEvents.last().text)
    assertListenerReadsFresh()
  }

  @Test fun compositionAfterCaretMovesUpdatesText() {
    input.setText("go ")
    moveCaret(1, 3)
    val ic = connection()
    ic.setComposingText("wor", 1)
    assertFresh("composing wor")
    assertEquals("go wor", input.text)
    ic.setComposingText("word", 1)
    assertFresh("composing word")
    assertEquals("go word", input.text)
    ic.finishComposingText()
    assertFresh("finish composing")
    assertEquals("go word", textEvents.last().text)
    assertNull(textEvents.last().markedTextRange)
    assertListenerReadsFresh()
  }

  @Test fun hardwareKeysAfterCaretMovesUpdateText() {
    input.setText("ac")
    moveCaret(0, 1)
    editor.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_B))
    editor.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_UP, KeyEvent.KEYCODE_B))
    assertFresh("key b")
    assertEquals("abc", input.text)
    moveCaret(2)
    editor.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DEL))
    editor.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_UP, KeyEvent.KEYCODE_DEL))
    assertFresh("key delete")
    assertEquals("ac", input.text)
    assertEquals("ac", selectionEvents.last().text)
    assertListenerReadsFresh()
  }

  @Test fun caretMovesKeepTextAndSetTextReplacesIt() {
    input.setText("hello")
    idle()
    textEvents.clear()
    selectionEvents.clear()
    moveCaret(1, 2, 3)
    assertTrue("caret moves must not send text events: $textEvents", textEvents.isEmpty())
    assertTrue("expected selection events", selectionEvents.isNotEmpty())
    assertTrue(selectionEvents.all { it.text == "hello" })
    editor.setText("world")
    assertFresh("EditText.setText")
    assertEquals("world", input.text)
    input.setText("again")
    assertFresh("TextInput.setText")
    assertEquals("again", input.text)
    assertListenerReadsFresh()
  }
}
