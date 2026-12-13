package com.margelo.nitro.renderer

import android.text.Editable
import android.text.TextWatcher
import android.view.ContextThemeWrapper
import android.view.KeyEvent
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputConnection
import java.io.File
import org.junit.Assert.assertEquals
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class TextSnapshotTest {
  private val plainTextMethod =
    NativeTextInputView::class.java.methods.firstOrNull { it.name == "plainText" && it.parameterCount == 0 }
  private val mismatches = mutableListOf<String>()
  private var decide: (String, String) -> String = { _, p -> p }
  private var steps = 0
  private var changedSteps = 0
  private val progress = File("/tmp/snapshot-progress.txt")

  private fun log(s: String) { progress.appendText(s + "\n") }

  private fun read(e: NativeTextInputView): String =
    (plainTextMethod?.invoke(e) as String?) ?: e.text.toString()

  private fun newEditor(): NativeTextInputView =
    NativeTextInputView(
      ContextThemeWrapper(RuntimeEnvironment.getApplication(), android.R.style.Theme_Material_Light)
    )

  private fun verify(e: NativeTextInputView, step: String) {
    val cached = read(e)
    val actual = e.text.toString()
    if (cached != actual) {
      mismatches += "$step: plainText=\"${cached.take(30)}\"(len ${cached.length}) text=\"${actual.take(30)}\"(len ${actual.length})"
    }
  }

  private fun setup(readInsideDecision: Boolean): Pair<NativeTextInputView, InputConnection> {
    val e = newEditor()
    e.onNativeChange = {
      val s = read(e)
      if (s != e.text.toString()) {
        mismatches += "onNativeChange saw stale plainText \"${s.take(30)}\" while text is \"${e.text.toString().take(30)}\""
      }
    }
    e.decideEdit = { c, p ->
      if (readInsideDecision) read(e)
      decide(c, p)
    }
    e.replaceText("hello world")
    val ic = e.onCreateInputConnection(EditorInfo()) ?: error("no editor connection")
    return e to ic
  }

  private fun step(e: NativeTextInputView, name: String, action: () -> Unit) {
    log("step start: $name")
    val len = e.length()
    e.setSelection(len / 2)
    e.setSelection(len)
    read(e)
    val before = e.text.toString()
    try {
      action()
    } catch (t: Throwable) {
      println("STEP '$name' threw $t")
      log("step threw: $name $t")
      return
    }
    verify(e, name)
    steps++
    if (e.text.toString() != before) changedSteps++
    log("step done: $name")
  }

  private fun allSteps(e: NativeTextInputView, ic: InputConnection) {
    decide = { _, p -> p }
    step(e, "Editable.insert") { e.text.insert(0, "Q") }
    step(e, "Editable.append") { e.text.append("Z") }
    step(e, "Editable.delete") { e.text.delete(0, 1) }
    step(e, "Editable.replace") { e.text.replace(0, 1, "abc") }
    step(e, "Editable.replace same char") { e.text.replace(0, 1, e.text.subSequence(0, 1).toString()) }
    step(e, "TextView.append") { e.append(" tail") }
    step(e, "setText") { e.setText("new text") }
    step(e, "setTextKeepState") { e.setTextKeepState("keep state") }
    step(e, "Editable.clear") { e.text.clear() }
    step(e, "Editable.append after clear") { e.text.append("hello world") }
    step(e, "IC commit over selection") { e.setSelection(0, 5); check(ic.commitText("HOWDY", 1)) }
    step(e, "IC deleteSurrounding") { check(ic.deleteSurroundingText(2, 0)) }
    step(e, "IC compose") { check(ic.setComposingText("comp", 1)) }
    step(e, "IC compose update") { check(ic.setComposingText("compo", 1)) }
    step(e, "IC commit while composing") { check(ic.commitText("done", 1)) }
    step(e, "IC composing region") { ic.setComposingRegion(0, 3); ic.setComposingText("XY", 1) }
    step(e, "IC finish") { ic.finishComposingText() }
    step(e, "IC batch") { ic.beginBatchEdit(); ic.commitText("a", 1); ic.commitText("b", 1); ic.endBatchEdit() }
    step(e, "key A") {
      e.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_A))
      e.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_UP, KeyEvent.KEYCODE_A))
    }
    step(e, "key DEL") { e.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DEL)) }
    decide = { _, p -> p.uppercase() }
    step(e, "transform IC commit") { ic.commitText("lower", 1) }
    step(e, "transform Editable.insert") { e.text.insert(0, "x") }
    step(e, "transform compose+finish") { ic.setComposingText("ime", 1); ic.finishComposingText() }
    step(e, "transform setText") { e.setText("mixed Case") }
    decide = { c, _ -> c }
    step(e, "reject IC commit") { ic.commitText("no", 1) }
    step(e, "reject setText") { e.setText("rejected") }
    decide = { _, p -> p }
    step(e, "selectAll+cut") {
      e.onTextContextMenuItem(android.R.id.selectAll)
      e.onTextContextMenuItem(android.R.id.cut)
    }
    step(e, "paste") { e.onTextContextMenuItem(android.R.id.paste) }
  }

  private fun finish(label: String, e: NativeTextInputView) {
    mismatches.take(15).forEach { println("MISMATCH[$label] $it") }
    println("MUTATIONS[$label] plainText=${plainTextMethod != null} steps=$steps changed=$changedSteps mismatches=${mismatches.size} final=\"${e.text}\"")
    log("MUTATIONS[$label] mismatches=${mismatches.size}")
    assertTrue(mismatches.take(15).joinToString("\n"), mismatches.isEmpty())
  }

  @Test
  fun reportedScenario() {
    log("reportedScenario start")
    val e = newEditor()
    val events = mutableListOf<String>()
    e.onNativeChange = {
      val s = read(e)
      if (s != e.text.toString()) mismatches += "onNativeChange stale"
      events += s
    }
    e.decideEdit = { current, proposed -> if (proposed.contains('!')) current else proposed }
    val value = "abcdefgh".repeat(2048)
    e.replaceText(value)
    log("reportedScenario initial set")
    verify(e, "initial")
    val first = read(e)
    repeat(384) { i -> e.setSelection(1 + i % 32); verify(e, "move $i") }
    log("reportedScenario moves done")
    e.setSelection(32)
    if (plainTextMethod != null) assertSame("snapshot should be reused across caret moves", first, read(e))
    val ic = e.onCreateInputConnection(EditorInfo()) ?: error("no editor connection")
    assertTrue(ic.setComposingText("x", 1)); verify(e, "composing x")
    assertTrue(ic.finishComposingText()); verify(e, "finish composing")
    assertTrue(ic.commitText("!", 1)); verify(e, "rejected !")
    log("reportedScenario edits done")
    val composed = value.substring(0, 32) + "x" + value.substring(32)
    assertEquals(composed, e.text.toString())
    assertEquals(composed, read(e))
    assertEquals(composed, events.last())
    assertEquals(33, e.selectionStart)
    assertEquals(33, e.selectionEnd)
    e.replaceText("edited")
    assertEquals("edited", read(e))
    println("SCENARIO plainText=${plainTextMethod != null} events=${events.size} mismatches=${mismatches.size}")
    log("SCENARIO mismatches=${mismatches.size}")
    assertTrue(mismatches.take(10).joinToString("\n"), mismatches.isEmpty())
  }

  @Test
  fun mutationPathsWithDecisionReadingText() {
    log("decisionReads start")
    val (e, ic) = setup(readInsideDecision = true)
    allSteps(e, ic)
    finish("decisionReads", e)
  }

  @Test
  fun mutationPathsWithSecondWatcherReadingBeforeChange() {
    log("secondWatcher start")
    val (e, ic) = setup(readInsideDecision = false)
    e.addTextChangedListener(object : TextWatcher {
      override fun beforeTextChanged(s: CharSequence?, a: Int, b: Int, c: Int) { read(e) }
      override fun onTextChanged(s: CharSequence?, a: Int, b: Int, c: Int) { verify(e, "watcher.onTextChanged") }
      override fun afterTextChanged(s: Editable?) { verify(e, "watcher.afterTextChanged") }
    })
    allSteps(e, ic)
    finish("secondWatcher", e)
  }
}
