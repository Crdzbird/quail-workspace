/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/contours.h"

#include <array>
#include <bit>
#include <cstddef>
#include <cstdint>

namespace quail::geometry {
namespace {

/// Directions: 0 right, 1 down, 2 left, 3 up.
constexpr std::array<int, 4> kDx = {1, 0, -1, 0};
constexpr std::array<int, 4> kDy = {0, 1, 0, -1};

/// The direction to go on in from a corner reached along `dir`, given the
/// set of edges that leave it: a right turn first, then straight on, then a
/// left turn; -1 for none.
constexpr int Turn(int dir, unsigned leaving) {
  for (const int turn : {1, 0, 3}) {
    const int next = (dir + turn) % 4;
    if (((leaving >> static_cast<unsigned>(next)) & 1U) != 0) {
      return next;
    }
  }
  return -1;
}

constexpr std::array<std::array<int, 16>, 4> kTurns = [] {
  std::array<std::array<int, 16>, 4> turns{};
  for (std::size_t dir = 0; dir < 4; ++dir) {
    for (std::size_t leaving = 0; leaving < 16; ++leaving) {
      turns.at(dir).at(leaving) =
          Turn(static_cast<int>(dir), static_cast<unsigned>(leaving));
    }
  }
  return turns;
}();

/// The borders between dark and light cells as directed edges, one bit per
/// direction for each corner of the grid.
class EdgeGrid {
 public:
  EdgeGrid(const std::vector<uint8_t>& mask, int width, int height)
      : stride_(static_cast<std::size_t>(width) + 1),
        leaving_(stride_ * (static_cast<std::size_t>(height) + 1), 0) {
    const std::size_t inner = stride_ - 1;
    const auto rows = static_cast<std::size_t>(height);
    /// Two rows of cells with a light cell on each side.
    std::vector<uint8_t> above(stride_ + 1, 0);
    std::vector<uint8_t> below(stride_ + 1, 0);
    for (std::size_t y = 0; y <= rows; ++y) {
      above.swap(below);
      for (std::size_t x = 0; x < inner; ++x) {
        const bool dark = y < rows && mask[(y * inner) + x] != 0;
        below[x + 1] = dark ? 1 : 0;
      }
      uint8_t* out = leaving_.data() + (y * stride_);
      for (std::size_t x = 0; x < stride_; ++x) {
        out[x] = Leaving(above[x], above[x + 1], below[x], below[x + 1]);
      }
    }
  }

  /// Follows every loop once, in reading order of its first corner, and
  /// passes its corners to `visit`.
  template <typename Visit>
  void ForEachLoop(Visit visit) {
    std::vector<GridPoint> corners;
    for (std::size_t at = 0; at < leaving_.size(); ++at) {
      while (leaving_[at] != 0) {
        const auto first = std::countr_zero(unsigned{leaving_[at]});
        Follow(at, first, corners);
        visit(corners);
      }
    }
  }

 private:
  /// The edges that leave a corner, given the cells around it (0 or 1).
  static uint8_t Leaving(unsigned above_left, unsigned above_right,
                         unsigned below_left, unsigned below_right) {
    const unsigned right = below_right & ~above_right;
    const unsigned down = below_left & ~below_right;
    const unsigned left = above_left & ~below_left;
    const unsigned up = above_right & ~above_left;
    return static_cast<uint8_t>(right | (down << 1U) | (left << 2U) |
                                (up << 3U));
  }

  void Follow(std::size_t start, int first, std::vector<GridPoint>& corners) {
    corners.clear();
    GridPoint p{
        .x = static_cast<int32_t>(start % stride_),
        .y = static_cast<int32_t>(start / stride_),
    };
    std::size_t at = start;
    int dir = first;
    while (true) {
      const auto d = static_cast<std::size_t>(dir);
      leaving_[at] &= static_cast<uint8_t>(~(1U << d));
      p.x += kDx[d];
      p.y += kDy[d];
      at = (static_cast<std::size_t>(p.y) * stride_) +
           static_cast<std::size_t>(p.x);
      const unsigned closing =
          at == start ? 1U << static_cast<unsigned>(first) : 0U;
      const int next = kTurns[d][leaving_[at] | closing];
      if (next < 0) {
        return;
      }
      if (next != dir) {
        corners.push_back(p);
      }
      if (at == start && next == first) {
        return;
      }
      dir = next;
    }
  }

  std::size_t stride_;
  std::vector<uint8_t> leaving_;
};

int32_t Sign(int32_t v) {
  return static_cast<int32_t>(v > 0) - static_cast<int32_t>(v < 0);
}

}

std::vector<std::vector<GridPoint>> TraceLoops(const std::vector<uint8_t>& mask,
                                               int width, int height) {
  std::vector<std::vector<GridPoint>> loops;
  EdgeGrid(mask, width, height).ForEachLoop([&](const auto& loop) {
    loops.push_back(loop);
  });
  return loops;
}

void AddContours(Path& path, const std::vector<uint8_t>& mask, int32_t cells,
                 int32_t convex, int32_t concave) {
  EdgeGrid(mask, cells, cells).ForEachLoop([&](const auto& loop) {
    AddRoundedLoop(path, loop, 0, 0, convex, concave, 0);
  });
}

void AddRoundedLoop(Path& path, const std::vector<GridPoint>& loop, int32_t ox,
                    int32_t oy, int32_t convex, int32_t concave,
                    uint16_t group) {
  const std::size_t n = loop.size();
  if (n < 3) {
    return;
  }
  /// A corner in units with the directions of its two sides.
  struct Corner {
    int32_t x, y, inx, iny, outx, outy, r;
  };
  const auto corner = [&](std::size_t i) {
    const GridPoint& prev = loop[i == 0 ? n - 1 : i - 1];
    const GridPoint& cur = loop[i];
    const GridPoint& next = loop[i + 1 == n ? 0 : i + 1];
    const int32_t inx = Sign(cur.x - prev.x);
    const int32_t iny = Sign(cur.y - prev.y);
    const int32_t outx = Sign(next.x - cur.x);
    const int32_t outy = Sign(next.y - cur.y);
    const bool is_convex = (inx * outy) - (iny * outx) > 0;
    return Corner{
        .x = ox + (cur.x * kUnit),
        .y = oy + (cur.y * kUnit),
        .inx = inx,
        .iny = iny,
        .outx = outx,
        .outy = outy,
        .r = is_convex ? convex : concave,
    };
  };
  const Corner first = corner(0);
  path.MoveTo(first.x + (first.r * first.outx),
              first.y + (first.r * first.outy), group);
  for (std::size_t j = 1; j <= n; ++j) {
    const Corner c = corner(j == n ? 0 : j);
    if (c.r == 0) {
      if (j < n) {
        path.LineTo(c.x, c.y);
      }
      continue;
    }
    const int32_t inner = c.r - Kappa(c.r);
    path.LineTo(c.x - (c.r * c.inx), c.y - (c.r * c.iny));
    path.CubicTo(c.x - (inner * c.inx), c.y - (inner * c.iny),
                 c.x + (inner * c.outx), c.y + (inner * c.outy),
                 c.x + (c.r * c.outx), c.y + (c.r * c.outy));
  }
  path.Close();
}

}
