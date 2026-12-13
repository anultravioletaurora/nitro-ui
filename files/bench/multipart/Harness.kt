package com.margelo.nitro.networking

import android.content.ContentResolver
import java.lang.management.ManagementFactory

private fun median(x: DoubleArray): Double {
  val s = x.sorted()
  return if (s.size % 2 == 1) s[s.size / 2] else (s[s.size / 2 - 1] + s[s.size / 2]) / 2.0
}

fun main(args: Array<String>) {
  val label = args[0]
  val fork = args[1]
  val warmup = 400
  val samples = 48
  val batch = 25
  val mx = ManagementFactory.getThreadMXBean() as com.sun.management.ThreadMXBean
  mx.isThreadAllocatedMemoryEnabled = true
  mx.isThreadCpuTimeEnabled = true
  val payload = ByteArray(1 shl 20) { 0x5a }
  val form = arrayOf(
    FormDataPart("title", "sample", null, null, null, null),
    FormDataPart("data", null, null, "data.bin", "application/octet-stream", ArrayBuffer(payload)),
  )
  val body = MultipartBody(form)
  val resolver = ContentResolver()
  val remote: (String) -> ByteArray = { throw IllegalStateException("unexpected remote read") }

  val (first, type) = body.encode(resolver, remote)
  val boundary = type.substringAfter("boundary=")
  val expected = ("--$boundary\r\nContent-Disposition: form-data; name=\"title\"\r\n\r\nsample\r\n" +
    "--$boundary\r\nContent-Disposition: form-data; name=\"data\"; filename=\"data.bin\"\r\nContent-Type: application/octet-stream\r\n\r\n").toByteArray() +
    payload + "\r\n--$boundary--\r\n".toByteArray()
  check(first.contentEquals(expected)) { "Encoded multipart body does not match expected bytes" }

  var sink = 0L
  repeat(warmup) { sink += body.encode(resolver, remote).first.size }

  val tid = Thread.currentThread().id
  val alloc = DoubleArray(samples)
  val cpu = DoubleArray(samples)
  val wall = DoubleArray(samples)
  for (i in 0 until samples) {
    val a0 = mx.getThreadAllocatedBytes(tid)
    val c0 = mx.currentThreadCpuTime
    val w0 = System.nanoTime()
    repeat(batch) {
      val r = body.encode(resolver, remote).first
      sink += r[r.size / 2]
    }
    val w1 = System.nanoTime()
    val c1 = mx.currentThreadCpuTime
    val a1 = mx.getThreadAllocatedBytes(tid)
    alloc[i] = (a1 - a0).toDouble() / batch
    cpu[i] = (c1 - c0) / 1000.0 / batch
    wall[i] = (w1 - w0) / 1000.0 / batch
  }
  println(String.format("RESULT %s fork=%s samples=%d batch=%d allocBytesPerEncode=%.0f cpuUsPerEncode=%.1f wallUsPerEncode=%.1f minCpuUs=%.1f sink=%d",
    label, fork, samples, batch, median(alloc), median(cpu), median(wall), cpu.min(), sink))
}
