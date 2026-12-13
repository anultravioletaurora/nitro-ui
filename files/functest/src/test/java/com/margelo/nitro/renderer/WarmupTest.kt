package com.margelo.nitro.renderer

import android.widget.EditText
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class WarmupTest {
  @Test
  fun warm() {
    EditText(RuntimeEnvironment.getApplication()).setText("warm")
    println("WARMUP ok")
  }
}
