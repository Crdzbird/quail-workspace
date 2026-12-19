/* SPDX-License-Identifier: Apache-2.0 */
#include "raster/edges.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <vector>

namespace quail::raster {
namespace {

using geometry::Verb;

/// Segments per curve.
constexpr int64_t kSegments = 16;

/// A cubic Bezier coordinate at i / kSegments for i = 1, 2, ..., times
/// kSegments cubed, by forward differences: exact, as every term is an
/// integer.
class CubicSteps {
 public:
  CubicSteps(int64_t p0, int64_t p1, int64_t p2, int64_t p3)
      : value_(p0 * kWhole),
        third_(6 * (p3 - (3 * p2) + (3 * p1) - p0)),
        second_(third_ + (6 * kSegments * (p2 - (2 * p1) + p0))),
        first_((third_ / 6) + (3 * kSegments * (p2 - (2 * p1) + p0)) +
               (3 * kSegments * kSegments * (p1 - p0))) {}

  /// The next point, truncated towards zero.
  int64_t Next() {
    value_ += first_;
    first_ += second_;
    second_ += third_;
    return value_ / kWhole;
  }

 private:
  static constexpr int64_t kWhole = kSegments * kSegments * kSegments;

  int64_t value_;
  /// The differences of third, second and first order.
  int64_t third_;
  int64_t second_;
  int64_t first_;
};

/// Collects the segments of one path.
class Collector {
 public:
  explicit Collector(const Grid& grid) : grid_(grid) {}

  void MoveTo(int64_t x, int64_t y) {
    x_ = x;
    y_ = y;
  }

  void LineTo(int64_t x, int64_t y) {
    Add(x_, y_, x, y);
    MoveTo(x, y);
  }

  void CubicTo(const std::array<int64_t, 6>& p) {
    CubicSteps x(x_, p[0], p[2], p[4]);
    CubicSteps y(y_, p[1], p[3], p[5]);
    for (int64_t i = 0; i < kSegments; ++i) {
      const int64_t next = x.Next();
      LineTo(next, y.Next());
    }
  }

  [[nodiscard]] Outline Build() const {
    return {
        .crossings = {crossings_, grid_.rows},
        .edges = {edges_, grid_.rows},
    };
  }

 private:
  void Add(int64_t x0, int64_t y0, int64_t x1, int64_t y1) {
    const bool down = y1 > y0;
    const int32_t first = SampleAt(down ? y0 : y1, grid_.rows);
    const int32_t end = SampleAt(down ? y1 : y0, grid_.rows);
    if (first >= end) {
      return;
    }
    Edge e{
        .first = first,
        .end = end,
        .winding = down ? 1 : -1,
        .side = static_cast<int32_t>(x1 > x0) - static_cast<int32_t>(x1 < x0),
        .x = x0,
    };
    const int64_t width = x1 > x0 ? x1 - x0 : x0 - x1;
    if (e.side != 0) {
      const int64_t sample = (first * kStep) + (kStep / 2);
      const int64_t along = (down ? sample - y0 : y0 - sample) * width;
      e.height = down ? y1 - y0 : y0 - y1;
      e.x += e.side * (along / e.height);
      e.remainder = along % e.height;
    }
    if (end - first == 1) {
      const int32_t sample = SampleAt(e.x, grid_.columns);
      crossings_.emplace_back(first,
                              Crossing{.sample = sample, .winding = e.winding});
      return;
    }
    if (e.side != 0) {
      const int64_t rise = kStep * width;
      e.step = int64_t{e.winding} * e.side * (rise / e.height);
      e.part = e.winding * (rise % e.height);
    }
    edges_.emplace_back(first, e);
  }

  Grid grid_;
  int64_t x_ = 0;
  int64_t y_ = 0;
  std::vector<std::pair<int32_t, Crossing>> crossings_;
  std::vector<std::pair<int32_t, Edge>> edges_;
};

}

Outline OutlineOf(const geometry::Path& path, int64_t scale, const Grid& grid) {
  Collector out(grid);
  const auto& points = path.points();
  std::size_t p = 0;
  int64_t start_x = 0;
  int64_t start_y = 0;
  const auto at = [&](std::size_t i) { return points[p + i] * scale; };
  for (const uint8_t v : path.verbs()) {
    switch (static_cast<Verb>(v)) {
      case Verb::kMove:
        out.LineTo(start_x, start_y);
        start_x = at(0);
        start_y = at(1);
        out.MoveTo(start_x, start_y);
        p += 2;
        break;
      case Verb::kLine:
        out.LineTo(at(0), at(1));
        p += 2;
        break;
      case Verb::kQuad:
        out.CubicTo({at(0), at(1), at(0), at(1), at(2), at(3)});
        p += 4;
        break;
      case Verb::kCubic:
        out.CubicTo({at(0), at(1), at(2), at(3), at(4), at(5)});
        p += 6;
        break;
      case Verb::kClose:
        out.LineTo(start_x, start_y);
        break;
    }
  }
  out.LineTo(start_x, start_y);
  return out.Build();
}

}
