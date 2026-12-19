/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_READER_LUMA_H_
#define QUAIL_READER_LUMA_H_

#include <cstddef>
#include <cstdint>

#include "ImageView.h"

namespace quail::reader {

/// Reads the luminance of an image of any zxing-cpp format: the pixel
/// layout is worked out once instead of per pixel.
class Luma {
 public:
  explicit Luma(const ZXing::ImageView& view)
      : base_(view.data(0, 0)),
        row_(view.rowStride()),
        pixel_(view.pixStride()) {
    const auto format = static_cast<uint32_t>(view.format());
    colour_ = ((format >> 24U) & 0xFFU) >= 3;
    red_ = (format >> 16U) & 0xFFU;
    green_ = (format >> 8U) & 0xFFU;
    blue_ = format & 0xFFU;
  }

  [[nodiscard]] uint8_t operator()(int x, int y) const {
    const uint8_t* p =
        base_ + (std::ptrdiff_t{y} * row_) + (std::ptrdiff_t{x} * pixel_);
    return colour_ ? Mix(p) : *p;
  }

  /// Writes the `width` pixels of row `y` to `out`.
  void Row(int y, int width, uint8_t* out) const {
    const uint8_t* p = base_ + (std::ptrdiff_t{y} * row_);
    for (int x = 0; x < width; ++x, p += pixel_) {
      out[x] = colour_ ? Mix(p) : *p;
    }
  }

 private:
  [[nodiscard]] uint8_t Mix(const uint8_t* p) const {
    return static_cast<uint8_t>(
        ((p[red_] * 306U) + (p[green_] * 601U) + (p[blue_] * 117U)) >> 10U);
  }

  const uint8_t* base_;
  std::ptrdiff_t row_;
  std::ptrdiff_t pixel_;
  bool colour_ = false;
  std::size_t red_ = 0;
  std::size_t green_ = 0;
  std::size_t blue_ = 0;
};

}

#endif
