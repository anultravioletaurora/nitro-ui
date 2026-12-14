// Conversion code copied verbatim from the head ImagePixels.cpp (JNI and bitmap locking removed).
#include "common.h"
#include <cstring>
#include <stdexcept>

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

void headImport(uint8_t* data, uint32_t stride, uint32_t width, uint32_t height, const uint8_t* source, int red, int green, int blue,
                int alpha, int pixelSize) {
  const auto convert = rowConverter(pixelSize, red, green, blue, alpha);
  for (uint32_t y = 0; y < height; ++y) {
    auto row = static_cast<uint8_t*>(data) + y * stride;
    auto input = source + static_cast<size_t>(y) * width * pixelSize;
    convert(row, input, width);
  }
}
