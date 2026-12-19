/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_READER_GRAY_IMAGE_H_
#define QUAIL_READER_GRAY_IMAGE_H_

#include <array>
#include <cstdint>
#include <vector>

#include "ImageView.h"

namespace quail::reader {

/// An 8-bit gray image.
struct GrayImage {
  int width = 0;
  int height = 0;
  std::vector<uint8_t> pixels;
};

/// Luminance of `view` (any zxing-cpp format), downscaled by `factor`
/// (1 or more) with box averaging.
GrayImage ToGray(const ZXing::ImageView& view, int factor);

/// Two binary images of `g`, one byte per pixel. In the first a pixel is 1
/// when it is darker than 92% of the mean over the square of `radius` around
/// it, clipped to the image; the second is the same for the inverted image.
std::array<std::vector<uint8_t>, 2> Binarize(const GrayImage& g, int radius);

/// `binary`, `width` pixels wide, with every set pixel grown by one pixel in
/// all eight directions.
std::vector<uint8_t> Grow(const std::vector<uint8_t>& binary, int width);

}

#endif
