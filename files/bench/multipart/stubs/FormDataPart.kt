package com.margelo.nitro.networking

class ArrayBuffer(private val data: ByteArray) {
  fun toByteArray(): ByteArray = data.copyOf()
}

class FormDataPart(
  val name: String,
  val value: String?,
  val fileUri: String?,
  val fileName: String?,
  val mimeType: String?,
  val bytes: ArrayBuffer?,
)
