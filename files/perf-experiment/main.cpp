#include "common.h"
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <ctime>
#include <vector>

namespace {
struct Format { const char* name; int red, green, blue, alpha, size; };
// Offsets match ImagePixels.kt.
const Format kFormats[] = {
  {"RGBA", 0, 1, 2, 3, 4}, {"BGRA", 2, 1, 0, 3, 4}, {"RGBX", 0, 1, 2, -1, 4}, {"RGB", 0, 1, 2, -1, 3},
  {"ARGB", 1, 2, 3, 0, 4}, {"ABGR", 3, 2, 1, 0, 4}, {"BGRX", 2, 1, 0, -1, 4}, {"XRGB", 1, 2, 3, -1, 4},
  {"XBGR", 3, 2, 1, -1, 4}, {"BGR", 2, 1, 0, -1, 3},
};
using Import = void (*)(uint8_t*, uint32_t, uint32_t, uint32_t, const uint8_t*, int, int, int, int, int);
Import volatile gBase = baseImport;
Import volatile gHead = headImport;

double clockMs(clockid_t id) {
  timespec t;
  clock_gettime(id, &t);
  return t.tv_sec * 1e3 + t.tv_nsec / 1e6;
}

uint64_t rngState = 0x9E3779B97F4A7C15ull;
uint64_t nextRandom() {
  rngState ^= rngState << 13;
  rngState ^= rngState >> 7;
  rngState ^= rngState << 17;
  return rngState;
}

bool verify(const Format& f, uint32_t w, uint32_t h, size_t misalign) {
  const size_t bytes = size_t(w) * h * f.size;
  std::vector<uint8_t> storage(bytes + 16);
  uint8_t* src = storage.data() + misalign;
  for (size_t i = 0; i < bytes; ++i) src[i] = uint8_t(nextRandom());
  const uint32_t stride = w * 4;
  std::vector<uint8_t> a(size_t(stride) * h, 0xCD), b(size_t(stride) * h, 0xCD);
  Import base = gBase, head = gHead;
  base(a.data(), stride, w, h, src, f.red, f.green, f.blue, f.alpha, f.size);
  head(b.data(), stride, w, h, src, f.red, f.green, f.blue, f.alpha, f.size);
  return a == b;
}

double median(std::vector<double> v) {
  std::sort(v.begin(), v.end());
  const size_t n = v.size();
  return n % 2 ? v[n / 2] : (v[n / 2 - 1] + v[n / 2]) / 2;
}

void bench(const Format& f, int pairs, uint64_t& checksum) {
  const uint32_t W = 768, H = 512;
  const int loads = 6;  // Same as rawPixels.ts run().
  std::vector<uint8_t> src(size_t(W) * H * f.size);
  for (auto& byte : src) byte = uint8_t(nextRandom());
  std::vector<std::vector<uint8_t>> dst(loads, std::vector<uint8_t>(size_t(W) * H * 4, 0));
  double wall = 0;
  auto sample = [&](bool head) {
    Import fn = head ? gHead : gBase;
    const double w0 = clockMs(CLOCK_MONOTONIC);
    const double t0 = clockMs(CLOCK_THREAD_CPUTIME_ID);
    for (int i = 0; i < loads; ++i) fn(dst[i].data(), W * 4, W, H, src.data(), f.red, f.green, f.blue, f.alpha, f.size);
    const double t1 = clockMs(CLOCK_THREAD_CPUTIME_ID);
    wall = clockMs(CLOCK_MONOTONIC) - w0;
    for (int i = 0; i < loads; ++i) checksum += dst[i][(i * 7919) % dst[i].size()];
    return t1 - t0;
  };
  for (int i = 0; i < 10; ++i) { sample(false); sample(true); }
  std::vector<double> base, head, baseWall, headWall, logRatio;
  for (int p = 0; p < pairs; ++p) {
    double b, h, bw, hw;
    if (p % 2 == 0) { b = sample(false); bw = wall; h = sample(true); hw = wall; }
    else { h = sample(true); hw = wall; b = sample(false); bw = wall; }
    base.push_back(b); head.push_back(h); baseWall.push_back(bw); headWall.push_back(hw);
    logRatio.push_back(std::log(h / b));
  }
  const double change = (std::exp(median(logRatio)) - 1) * 100;
  std::vector<double> boots;
  for (int r = 0; r < 2000; ++r) {
    std::vector<double> s(pairs);
    for (int i = 0; i < pairs; ++i) s[i] = logRatio[nextRandom() % pairs];
    boots.push_back(median(s));
  }
  std::sort(boots.begin(), boots.end());
  const double lo = (std::exp(boots[50]) - 1) * 100, hi = (std::exp(boots[1949]) - 1) * 100;
  int faster = 0;
  for (double r : logRatio) faster += r < 0;
  std::printf("%-5s n=%d pairs x %d loads of %ux%u | threadCpu median base %.3f ms head %.3f ms | paired change %+.2f%% [95%% CI %+.2f%%, %+.2f%%] head faster in %d/%d | wall median base %.3f ms head %.3f ms\n",
              f.name, pairs, loads, W, H, median(base), median(head), change, lo, hi, faster, pairs, median(baseWall), median(headWall));
}
} // namespace

int main(int argc, char** argv) {
  const char* label = argc > 1 ? argv[1] : "?";
  int pairs = argc > 2 ? std::atoi(argv[2]) : 64;
  bool ok = true;
  for (const auto& f : kFormats) {
    for (size_t mis = 0; mis < 4; ++mis) {
      ok &= verify(f, 37, 7, mis);
      ok &= verify(f, 768, 512, mis);
    }
  }
  std::printf("[%s] correctness base==head for all 10 formats (37x7, 768x512, 4 source alignments): %s\n", label, ok ? "PASS" : "FAIL");
  if (!ok) return 1;
  uint64_t checksum = 0;
  for (int round = 0; round < 2; ++round) {
    std::printf("[%s] round %d (PR-measured formats first)\n", label, round + 1);
    for (const auto& f : kFormats) bench(f, pairs, checksum);
  }
  std::printf("[%s] checksum %llu\n", label, (unsigned long long)checksum);
  return 0;
}
