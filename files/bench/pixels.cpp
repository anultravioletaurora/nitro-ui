// Standalone extraction of ImagePixels::importPixels conversion loops (base 92df87cd vs head 0bf63f25).
// JNI/Bitmap parts are replaced by a plain destination buffer with stride = width * 4.
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <stdexcept>
#include <vector>
#include <time.h>

namespace base_impl {
__attribute__((noinline)) void importPixels(void* data, uint32_t width, uint32_t height, uint32_t stride, const uint8_t* source, int red,
                                            int green, int blue, int alpha, int pixelSize) {
  if ((pixelSize != 3 && pixelSize != 4) || red < 0 || red >= pixelSize || green < 0 || green >= pixelSize || blue < 0 ||
      blue >= pixelSize || alpha < -1 || alpha >= pixelSize)
    throw std::invalid_argument("Invalid image channel layout.");
  for (uint32_t y = 0; y < height; ++y) {
    auto row = static_cast<uint8_t*>(data) + y * stride;
    auto input = source + static_cast<size_t>(y) * width * pixelSize;
    if (pixelSize == 4 && red == 0 && green == 1 && blue == 2 && alpha == 3) {
      std::memcpy(row, input, static_cast<size_t>(width) * 4);
      continue;
    }
    for (uint32_t x = 0; x < width; ++x) {
      row[0] = input[red];
      row[1] = input[green];
      row[2] = input[blue];
      row[3] = alpha >= 0 ? input[alpha] : 255;
      row += 4;
      input += pixelSize;
    }
  }
}
} // namespace base_impl

namespace head_impl {
namespace {
  template <int Size, int Red, int Green, int Blue, int Alpha>
  void convertRow(uint8_t* __restrict row, const uint8_t* __restrict input, uint32_t width) {
    for (uint32_t x = 0; x < width; ++x) {
      if constexpr (Size == 4) {
        uint32_t pixel;
        std::memcpy(&pixel, input, 4);
        const uint32_t r = (pixel >> (8 * Red)) & 255;
        const uint32_t g = (pixel >> (8 * Green)) & 255;
        const uint32_t b = (pixel >> (8 * Blue)) & 255;
        uint32_t rgba = r | (g << 8) | (b << 16);
        if constexpr (Alpha >= 0)
          rgba |= (pixel >> (8 * Alpha)) << 24;
        else
          rgba |= 0xff000000u;
        std::memcpy(row, &rgba, 4);
      } else {
        row[0] = input[Red];
        row[1] = input[Green];
        row[2] = input[Blue];
        row[3] = 255;
      }
      row += 4;
      input += Size;
    }
  }

  using RowConverter = void (*)(uint8_t*, const uint8_t*, uint32_t);

  RowConverter rowConverter(int size, int red, int green, int blue, int alpha) {
    if (size == 4 && green == 1) {
      if (red == 0 && blue == 2 && alpha == 3)
        return [](uint8_t* row, const uint8_t* input, uint32_t width) { std::memcpy(row, input, static_cast<size_t>(width) * 4); };
      if (red == 0 && blue == 2 && alpha == -1) return convertRow<4, 0, 1, 2, -1>;
      if (red == 2 && blue == 0 && alpha == 3) return convertRow<4, 2, 1, 0, 3>;
      if (red == 2 && blue == 0 && alpha == -1) return convertRow<4, 2, 1, 0, -1>;
    }
    if (size == 4 && green == 2) {
      if (red == 1 && blue == 3 && alpha == 0) return convertRow<4, 1, 2, 3, 0>;
      if (red == 1 && blue == 3 && alpha == -1) return convertRow<4, 1, 2, 3, -1>;
      if (red == 3 && blue == 1 && alpha == 0) return convertRow<4, 3, 2, 1, 0>;
      if (red == 3 && blue == 1 && alpha == -1) return convertRow<4, 3, 2, 1, -1>;
    }
    if (size == 3 && green == 1 && alpha == -1) {
      if (red == 0 && blue == 2) return convertRow<3, 0, 1, 2, -1>;
      if (red == 2 && blue == 0) return convertRow<3, 2, 1, 0, -1>;
    }
    throw std::invalid_argument("Invalid image channel layout.");
  }
} // namespace

__attribute__((noinline)) void importPixels(void* data, uint32_t width, uint32_t height, uint32_t stride, const uint8_t* source, int red,
                                            int green, int blue, int alpha, int pixelSize) {
  const auto convert = rowConverter(pixelSize, red, green, blue, alpha);
  for (uint32_t y = 0; y < height; ++y) {
    auto row = static_cast<uint8_t*>(data) + y * stride;
    auto input = source + static_cast<size_t>(y) * width * pixelSize;
    convert(row, input, width);
  }
}
} // namespace head_impl

static double threadCpuNs() {
  timespec ts;
  clock_gettime(CLOCK_THREAD_CPUTIME_ID, &ts);
  return ts.tv_sec * 1e9 + ts.tv_nsec;
}

struct Format { const char* name; int r, g, b, a, size; };
using Fn = void (*)(void*, uint32_t, uint32_t, uint32_t, const uint8_t*, int, int, int, int, int);

static volatile int vR, vG, vB, vA, vS;

static double sample(Fn fn, uint8_t* dst, const uint8_t* src, uint32_t w, uint32_t h, int reps) {
  const int r = vR, g = vG, b = vB, a = vA, s = vS;
  double t0 = threadCpuNs();
  for (int i = 0; i < reps; ++i) {
    fn(dst, w, h, w * 4, src, r, g, b, a, s);
    asm volatile("" : : "r"(dst) : "memory");
  }
  return (threadCpuNs() - t0) / reps / 1e6; // ms per image
}

static double median(std::vector<double> v) {
  std::sort(v.begin(), v.end());
  size_t n = v.size();
  return n % 2 ? v[n / 2] : (v[n / 2 - 1] + v[n / 2]) / 2;
}

int main(int argc, char** argv) {
  const uint32_t W = 1920, H = 1080;
  const int pairs = argc > 1 ? atoi(argv[1]) : 40;
  const int reps = argc > 2 ? atoi(argv[2]) : 10;
  const Format formats[] = {
    {"RGBA", 0, 1, 2, 3, 4}, {"BGRA", 2, 1, 0, 3, 4}, {"RGBX", 0, 1, 2, -1, 4}, {"RGB", 0, 1, 2, -1, 3}, {"ARGB", 1, 2, 3, 0, 4},
  };
  std::vector<uint8_t> src(static_cast<size_t>(W) * H * 4);
  uint32_t seed = 12345;
  for (auto& c : src) { seed = seed * 1103515245u + 12345u; c = static_cast<uint8_t>(seed >> 16); }
  std::vector<uint8_t> dstA(static_cast<size_t>(W) * H * 4), dstB(static_cast<size_t>(W) * H * 4);
  printf("image %ux%u, %d interleaved base/head pairs, %d conversions per sample, warmup 5 samples each\n", W, H, pairs, reps);
  printf("%-5s %14s %14s %12s %12s %10s\n", "fmt", "base med ms", "head med ms", "base min", "head min", "reduction");
  for (const auto& f : formats) {
    vR = f.r; vG = f.g; vB = f.b; vA = f.a; vS = f.size;
    // correctness: outputs must match
    base_impl::importPixels(dstA.data(), W, H, W * 4, src.data(), vR, vG, vB, vA, vS);
    head_impl::importPixels(dstB.data(), W, H, W * 4, src.data(), vR, vG, vB, vA, vS);
    if (dstA != dstB) { printf("MISMATCH for %s\n", f.name); return 1; }
    for (int i = 0; i < 5; ++i) {
      sample(base_impl::importPixels, dstA.data(), src.data(), W, H, reps);
      sample(head_impl::importPixels, dstB.data(), src.data(), W, H, reps);
    }
    std::vector<double> bs, hs, ratios;
    for (int p = 0; p < pairs; ++p) {
      double b, h;
      if (p % 2 == 0) {
        b = sample(base_impl::importPixels, dstA.data(), src.data(), W, H, reps);
        h = sample(head_impl::importPixels, dstB.data(), src.data(), W, H, reps);
      } else {
        h = sample(head_impl::importPixels, dstB.data(), src.data(), W, H, reps);
        b = sample(base_impl::importPixels, dstA.data(), src.data(), W, H, reps);
      }
      bs.push_back(b); hs.push_back(h); ratios.push_back(h / b);
    }
    double mb = median(bs), mh = median(hs);
    printf("%-5s %14.4f %14.4f %12.4f %12.4f %9.1f%%  (median pair ratio head/base %.3f)\n", f.name, mb, mh,
           *std::min_element(bs.begin(), bs.end()), *std::min_element(hs.begin(), hs.end()), 100.0 * (1 - mh / mb), median(ratios));
  }
  unsigned long sum = 0;
  for (auto c : dstA) sum += c;
  for (auto c : dstB) sum += c;
  printf("checksum %lu\n", sum);
  return 0;
}
