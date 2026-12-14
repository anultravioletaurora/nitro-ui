#pragma once
#include <cstddef>
#include <cstdint>

void baseImport(uint8_t* data, uint32_t stride, uint32_t width, uint32_t height, const uint8_t* source, int red, int green, int blue,
                int alpha, int pixelSize);
void headImport(uint8_t* data, uint32_t stride, uint32_t width, uint32_t height, const uint8_t* source, int red, int green, int blue,
                int alpha, int pixelSize);
