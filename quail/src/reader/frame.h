/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_READER_FRAME_H_
#define QUAIL_READER_FRAME_H_

#include <cstdint>

namespace quail::reader {

/// Pixel layouts the reader accepts without conversion. The Y plane of a
/// YUV frame is passed as gray8.
enum class PixelFormat : uint8_t { kGray8 = 0, kRgba8888 = 1, kBgra8888 = 2 };

/// Largest accepted width or height (ADR 0008).
inline constexpr int32_t kMaxSide = 8192;

/// Largest accepted width times height (ADR 0008).
inline constexpr int64_t kMaxPixels = 33554432;

/// A rectangle in source pixels.
struct Rect {
  int32_t left = 0;
  int32_t top = 0;
  int32_t width = 0;
  int32_t height = 0;
};

/// A caller-owned frame. The reader crops it to `crop` (an empty crop means
/// the whole frame), then rotates it clockwise by `rotation` degrees.
struct Frame {
  const uint8_t* pixels = nullptr;
  int64_t length = 0;
  int32_t width = 0;
  int32_t height = 0;
  int32_t row_stride = 0;
  PixelFormat format = PixelFormat::kGray8;
  int32_t rotation = 0;
  Rect crop;
};

/// A point in pixels.
struct Point {
  int32_t x = 0;
  int32_t y = 0;
};

/// Bytes per pixel of `format`, or 0 for an unknown value.
int32_t BytesPerPixel(PixelFormat format);

/// Whether every field of `frame` is in range and its buffer covers every
/// row it claims, so the reader never reads outside it.
bool ValidFrame(const Frame& frame);

/// The crop of a valid frame, with an empty crop expanded to the frame.
Rect EffectiveCrop(const Frame& frame);

/// Maps a pixel of the cropped and rotated view back to source pixels.
Point ToSource(const Frame& frame, Point view);

}

#endif
