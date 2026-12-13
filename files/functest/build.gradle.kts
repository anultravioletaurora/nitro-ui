plugins {
  id("com.android.library") version "8.13.2"
  id("org.jetbrains.kotlin.android") version "2.2.0"
}

android {
  namespace = "com.margelo.nitro.renderer"
  compileSdk = 35
  defaultConfig { minSdk = 26 }
  compileOptions {
    sourceCompatibility = JavaVersion.VERSION_17
    targetCompatibility = JavaVersion.VERSION_17
  }
}

dependencies {
  implementation("androidx.annotation:annotation:1.9.1")
  testImplementation("junit:junit:4.13.2")
  testImplementation("org.robolectric:robolectric:4.14.1")
}

tasks.withType<Test>().configureEach {
  testLogging {
    events("passed", "failed", "skipped", "standard_out")
    exceptionFormat = org.gradle.api.tasks.testing.logging.TestExceptionFormat.FULL
    showStandardStreams = true
  }
}
