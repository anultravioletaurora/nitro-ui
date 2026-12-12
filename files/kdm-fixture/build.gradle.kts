import org.gradle.api.tasks.testing.logging.TestExceptionFormat
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
  id("com.android.library") version "8.13.2"
  id("org.jetbrains.kotlin.android") version "2.2.0"
}

android {
  namespace = "com.margelo.nitro.renderer.fixture"
  compileSdk = 35
  defaultConfig { minSdk = 24 }
  compileOptions {
    sourceCompatibility = JavaVersion.VERSION_17
    targetCompatibility = JavaVersion.VERSION_17
  }
  testOptions { unitTests { isIncludeAndroidResources = true } }
}

kotlin { compilerOptions { jvmTarget.set(JvmTarget.JVM_17) } }

dependencies {
  implementation("androidx.annotation:annotation:1.9.1")
  testImplementation("junit:junit:4.13.2")
  testImplementation("org.robolectric:robolectric:4.14.1")
}

tasks.withType<Test>().configureEach {
  testLogging {
    events("passed", "failed", "skipped")
    showStandardStreams = true
    exceptionFormat = TestExceptionFormat.FULL
  }
}
