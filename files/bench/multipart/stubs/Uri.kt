package android.net

class Uri private constructor(val value: String) {
  companion object {
    @JvmStatic fun fromFile(file: java.io.File): Uri = Uri("file://" + file.path)
    @JvmStatic fun parse(value: String): Uri = Uri(value)
  }
}
