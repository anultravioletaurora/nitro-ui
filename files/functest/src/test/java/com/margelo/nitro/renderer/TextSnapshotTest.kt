package com.margelo.nitro.renderer

import android.text.Editable
import android.text.TextWatcher
import android.view.ContextThemeWrapper
import android.view.KeyEvent
import android.view.inputmethod.EditorInfo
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
  private var threw = 0
  private var currentStep = "init"

  private fun read(e: NativeTextInputView): String =
    (plainTextMethod?.invoke(e) as String?) ?: e.text.toString()

  private fun newEditor(): NativeTextInputView =
    NativeTextInputView(ContextThemeWrapper(RuntimeEnvironment.getApplication(), android.R.style.Theme_Material_Light))

  private fun clean(s: String) = s.take(24).replace(Regex("[^ -~]"), "?")

  private fun verify(e: NativeTextInputView, where: String) {
    val cached = read(e)
    val actual = e.text.toString()
    if (cached != actual) {
      mismatches += "[$currentStep] $where: plainText=\"${clean(cached)}\"(len ${cached.length}) text=\"${clean(actual)}\"(len ${actual.length})"
    }
  }

  private fun step(e: NativeTextInputView, name: String, action: () -> Unit) {
    currentStep = name
    val len = e.length()
    e.setSelection(len / 2)
    e.setSelection(len)
    read(e)
    val before = e.text.toString()
    try {
      action()
    } catch (t: Throwable) {
      threw++
      println("STEP '$name' threw ${t.javaClass.simpleName}: ${t.message?.take(120)}")
      return
    }
    verify(e, "after step")
    steps++
    if (e.text.toString() != before) changedSteps++
  }

  private fun setup(secondWatcher: Boolean): NativeTextInputView {
    val e = newEditor()
    e.onNativeChange = {
      val s = read(e)
      if (s != e.text.toString()) {
        mismatches += "[$currentStep] onNativeChange saw stale plainText \"${clean(s)}\"(len ${s.length}) while text is \"${clean(e.text.toString())}\""
      }
    }
    e.decideEdit = { c, p -> decide(c, p) }
    currentStep = "initial replaceText"
    e.replaceText("hello world")
    if (secondWatcher) {
      e.addTextChangedListener(object : TextWatcher {
        override fun beforeTextChanged(s: CharSequence?, a: Int, b: Int, c: Int) { read(e) }
        override fun onTextChanged(s: CharSequence?, a: Int, b: Int, c: Int) { verify(e, "watcher.onTextChanged") }
        override fun afterTextChanged(s: Editable?) { verify(e, "watcher.afterTextChanged") }
      })
    }
    return e
  }

  private fun runSteps(e: NativeTextInputView) {
    val ic = e.onCreateInputConnection(EditorInfo()) ?: error("no editor connection")
    decide = { _, p -> p }
    step(e, "Editable.insert") { e.text.insert(0, "Q") }
    step(e, "Editable.append") { e.text.append("Z") }
    step(e, "Editable.delete") { e.text.delete(0, 1) }
    step(e, "Editable.replace") { e.text.replace(0, 1, "abc") }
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
    step(e, "transform setText") { e.setText("mixed Case") }
    decide = { c, _ -> c }
    step(e, "reject IC commit") { ic.commitText("no", 1) }
    step(e, "reject setText") { e.setText("rejected") }
    decide = { _, p -> p }
    step(e, "compose then rejected commit") {
      check(ic.setComposingText("x", 1)); check(ic.finishComposingText())
      decide = { c, p -> if (p.contains('!')) c else p }
      ic.commitText("!", 1)
      decide = { _, p -> p }
    }
  }

  private fun report(tag: String, e: NativeTextInputView) {
    mismatches.take(12).forEach { println("MISMATCH $tag $it") }
    println("SUMMARY $tag plainText=${plainTextMethod != null} steps=$steps changed=$changedSteps threw=$threw mismatches=${mismatches.size} final=\"${clean(e.text.toString())}\"")
    assertTrue("$tag mismatches=${mismatches.size}", mismatches.isEmpty())
  }

  @Test
  fun mutationPaths() {
    val e = setup(secondWatcher = false)
    runSteps(e)
    report("plain", e)
  }

  @Test
  fun mutationPathsWithSecondWatcher() {
    val e = setup(secondWatcher = true)
    runSteps(e)
    report("secondWatcher", e)
  }

  @Test
  fun caretMovesReuseSnapshot() {
    val e = newEditor()
    e.replaceText("abcdefgh".repeat(512))
    val first = read(e)
    var same = 0
    for (i in 1..64) {
      e.setSelection(i * 7)
      if (read(e) === first) same++
    }
    val ok = read(e) == e.text.toString()
    println("SUMMARY caret plainText=${plainTextMethod != null} sameInstance=$same/64 equal=$ok")
    assertTrue("snapshot differs from text after caret moves", ok)
    if (plainTextMethod != null) assertTrue("snapshot not reused across caret moves ($same/64)", same == 64)
  }
}
