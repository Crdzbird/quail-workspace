/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_READER_GRAY_IMAGE_H_
#define QUAIL_READER_GRAY_IMAGE_H_

#include <cstdint>
#include <vector>

#include "ImageView.h"

namespace quail::reader {

/// An 8-bit gray image with its integral image for local means.
struct GrayImage {
  int width = 0;
  int height = 0;
  std::vector<uint8_t> pixels;
  std::vector<int64_t> integral;
};

/// The pixel of `g` at (x, y), clamped to the image.
[[nodiscard]] uint8_t PixelAt(const GrayImage& g, int x, int y);

/// Bilinear sample of `g` at (x, y), or -1 outside the image.
[[nodiscard]] double SampleBilinear(const GrayImage& g, double x, double y);

/// Mean of `g` over the square of `radius` around (x, y), clipped to the
/// image.
[[nodiscard]] double LocalMean(const GrayImage& g, int x, int y, int radius);

/// Luminance of `view` (any zxing-cpp format), downscaled by `factor`
/// (1 or more) with box averaging, optionally inverted, with its integral.
GrayImage ToGray(const ZXing::ImageView& view, int factor, bool invert);

/// One byte per pixel, 1 where the pixel is darker than 92% of its local
/// mean over `radius`, then dilated by `grow` pixels.
std::vector<uint8_t> Binarize(const GrayImage& g, int radius, int grow);

}

#endif
