/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/pattern_canvas.h"

#include <cmath>
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <vector>

#include "encoder/cell_index.h"

namespace quail::geometry {
namespace {

/// Where the ease towards a neighbouring module starts, and its width,
/// in units from the middle of a module: 0.35 and 0.3 module.
constexpr int64_t kEaseFrom = (kUnit * 35) / 100;
constexpr int64_t kEaseWidth = (kUnit * 30) / 100;

/// The value of cell (x, y) in `cells`, one of the canvas's grids.
int64_t At(const PatternCanvas& c, const std::vector<uint8_t>& cells, int64_t x,
           int64_t y) {
  if (x < 0 || y < 0 || x >= c.cells || y >= c.cells) {
    return 0;
  }
  return cells[CellIndex(static_cast<int32_t>(x), static_cast<int32_t>(y),
                         c.cells)];
}

/// The darkness along one axis, Q10: the module's own, eased half way
/// towards the neighbour across its nearer edge in the last 0.15 module.
int64_t Axis(const PatternCanvas& c, int64_t own, int64_t mx, int64_t my,
             int64_t frac, bool horizontal) {
  const int64_t off = std::abs(frac - (kUnit / 2));
  if (off <= kEaseFrom) {
    return own * kOneQ10;
  }
  const int64_t ease = ((off - kEaseFrom) * kOneQ10) / kEaseWidth;
  const int64_t step = frac < kUnit / 2 ? -1 : 1;
  const int64_t other =
      horizontal ? At(c, c.ink, mx + step, my) : At(c, c.ink, mx, my + step);
  return (own * kOneQ10) + ((other - own) * ease);
}

}

/// The floating point root of a 53 bit integer is off by less than one, so
/// checking both neighbours makes it exact on every platform.
int64_t ISqrt(int64_t v) {
  if (v <= 0) {
    return 0;
  }
  auto root = static_cast<int64_t>(std::sqrt(static_cast<double>(v)));
  while (root * root > v) {
    --root;
  }
  while ((root + 1) * (root + 1) <= v) {
    ++root;
  }
  return root;
}

int64_t FloorCell(int64_t v) {
  return v >= 0 ? v / kUnit : -((-v + kUnit - 1) / kUnit);
}

int64_t AreaOfCell(const PatternCanvas& canvas, int64_t x, int64_t y) {
  return At(canvas, canvas.area, x, y);
}

int64_t AreaAt(const PatternCanvas& canvas, int64_t x, int64_t y) {
  return AreaOfCell(canvas, FloorCell(x), FloorCell(y));
}

int64_t Darkness(const PatternCanvas& canvas, int64_t x, int64_t y) {
  const int64_t mx = FloorCell(x);
  const int64_t my = FloorCell(y);
  const int64_t own = At(canvas, canvas.ink, mx, my);
  return (Axis(canvas, own, mx, my, x - (mx * kUnit), true) +
          Axis(canvas, own, mx, my, y - (my * kUnit), false)) /
         2;
}

int64_t Cover(const PatternSpec& spec, int64_t darkness) {
  return spec.light + (((spec.dark - spec.light) * darkness) / kOneQ10);
}

}
