/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/frame.h"

#include <cstdint>

namespace quail::reader {

int32_t BytesPerPixel(PixelFormat format) {
  switch (format) {
    case PixelFormat::kGray8:
      return 1;
    case PixelFormat::kRgba8888:
    case PixelFormat::kBgra8888:
      return 4;
  }
  return 0;
}

Rect EffectiveCrop(const Frame& frame) {
  if (frame.crop.width == 0 && frame.crop.height == 0) {
    return {.left = 0, .top = 0, .width = frame.width, .height = frame.height};
  }
  return frame.crop;
}

bool ValidFrame(const Frame& frame) {
  const int32_t bpp = BytesPerPixel(frame.format);
  if (frame.pixels == nullptr || bpp == 0 || frame.width < 1 ||
      frame.height < 1 || frame.width > kMaxSide || frame.height > kMaxSide ||
      static_cast<int64_t>(frame.width) * frame.height > kMaxPixels) {
    return false;
  }
  const int64_t row = static_cast<int64_t>(frame.width) * bpp;
  if (frame.row_stride < row ||
      frame.length <
          (static_cast<int64_t>(frame.row_stride) * (frame.height - 1)) + row) {
    return false;
  }
  if (frame.rotation != 0 && frame.rotation != 90 && frame.rotation != 180 &&
      frame.rotation != 270) {
    return false;
  }
  const Rect crop = EffectiveCrop(frame);
  return crop.left >= 0 && crop.top >= 0 && crop.width >= 1 &&
         crop.height >= 1 &&
         static_cast<int64_t>(crop.left) + crop.width <= frame.width &&
         static_cast<int64_t>(crop.top) + crop.height <= frame.height;
}

Point ToSource(const Frame& frame, Point view) {
  const Rect crop = EffectiveCrop(frame);
  const int32_t w = crop.width;
  const int32_t h = crop.height;
  Point p = view;
  switch (frame.rotation) {
    case 90:
      p = {.x = view.y, .y = h - 1 - view.x};
      break;
    case 180:
      p = {.x = w - 1 - view.x, .y = h - 1 - view.y};
      break;
    case 270:
      p = {.x = w - 1 - view.y, .y = view.x};
      break;
    default:
      break;
  }
  return {.x = p.x + crop.left, .y = p.y + crop.top};
}

}
