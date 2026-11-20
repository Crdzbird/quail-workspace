/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_READER_COMPONENTS_H_
#define QUAIL_READER_COMPONENTS_H_

#include <cstdint>
#include <vector>

namespace quail::reader {

/// A connected set of dark pixels.
struct Component {
  int min_x = 0;
  int min_y = 0;
  int max_x = 0;
  int max_y = 0;
  int64_t area = 0;
  double cx = 0;
  double cy = 0;
};

/// The width of the bounding box of `c` in pixels.
[[nodiscard]] inline int Width(const Component& c) {
  return c.max_x - c.min_x + 1;
}

/// The height of the bounding box of `c` in pixels.
[[nodiscard]] inline int Height(const Component& c) {
  return c.max_y - c.min_y + 1;
}

/// The 8-connected dark components of a `width` x `height` binary image
/// (one byte per pixel, non-zero dark), at most `limit` of them (the
/// largest are kept when there are more).
std::vector<Component> LabelDark(const std::vector<uint8_t>& binary, int width,
                                 int height, std::size_t limit);

}

#endif
