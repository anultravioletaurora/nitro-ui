// Conversion loop copied verbatim from the base ImagePixels::importPixels (JNI and bitmap locking removed).
#include "common.h"
#include <cstring>
#include <stdexcept>

void baseImport(uint8_t* data, uint32_t stride, uint32_t width, uint32_t height, const uint8_t* source, int red, int green, int blue,
                int alpha, int pixelSize) {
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
