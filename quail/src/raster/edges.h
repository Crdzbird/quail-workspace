/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_RASTER_EDGES_H_
#define QUAIL_RASTER_EDGES_H_

#include <cstddef>
#include <cstdint>
#include <span>
#include <utility>
#include <vector>

#include "geometry/path.h"

namespace quail::raster {

/// Sub-samples per pixel along each axis.
inline constexpr int32_t kSub = 4;

/// Distance between sub-sample rows or columns in edge coordinates, which
/// are path units times `2 * kSub * pixels per module`. Sample n lies at
/// `n * kStep + kStep / 2`.
inline constexpr int64_t kStep = int64_t{2} * geometry::kUnit;

/// The sub-sample grid of an image.
struct Grid {
  int32_t rows = 0;
  int32_t columns = 0;
};

/// The first sample of `count` at or after coordinate `x`.
inline int32_t SampleAt(int64_t x, int32_t count) {
  const int64_t from_half = x + (kStep / 2) - 1;
  if (from_half < 0) {
    return 0;
  }
  const int64_t sample = from_half / kStep;
  return sample < count ? static_cast<int32_t>(sample) : count;
}

/// Where a path crosses one sub-row: samples from `sample` on lie past it.
struct Crossing {
  int32_t sample = 0;
  /// 1 when the path runs down there, -1 when it runs up.
  int32_t winding = 0;
};

/// A line segment crossing two or more sub-rows, stepped from row to row
/// with exact integer arithmetic: the crossing is `x` plus the part
/// `remainder / height` that truncation leaves out.
struct Edge {
  int32_t first = 0;
  int32_t end = 0;
  int32_t winding = 0;
  /// Direction in which the crossing leaves the segment's first point: 1,
  /// -1, or 0 for a vertical segment.
  int32_t side = 0;
  int64_t x = 0;
  int64_t step = 0;
  int64_t remainder = 0;
  /// Change of the remainder per row; negative for segments running up.
  int64_t part = 0;
  int64_t height = 1;
};

/// Moves the crossing of `e` to the next sub-row.
inline void Step(Edge& e) {
  e.x += e.step;
  e.remainder += e.part;
  if (e.remainder >= e.height) {
    e.remainder -= e.height;
    e.x += e.side;
  }
  if (e.remainder < 0) {
    e.remainder += e.height;
    e.x -= e.side;
  }
}

/// Items grouped by the sub-row they start on, in the order they were added.
template <typename T>
class ByRow {
 public:
  ByRow() = default;
  ByRow(const std::vector<std::pair<int32_t, T>>& items, int32_t rows)
      : start_(static_cast<std::size_t>(rows) + 1, 0), items_(items.size()) {
    for (const auto& [row, item] : items) {
      ++start_[static_cast<std::size_t>(row) + 1];
    }
    for (std::size_t i = 1; i < start_.size(); ++i) {
      start_[i] += start_[i - 1];
    }
    std::vector<std::size_t> at(start_.begin(), start_.end() - 1);
    for (const auto& [row, item] : items) {
      items_[at[static_cast<std::size_t>(row)]++] = item;
    }
  }

  [[nodiscard]] std::span<const T> operator[](int32_t row) const {
    const auto r = static_cast<std::size_t>(row);
    return std::span(items_).subspan(start_[r], start_[r + 1] - start_[r]);
  }

 private:
  std::vector<std::size_t> start_;
  std::vector<T> items_;
};

/// The outline of a path on a sub-sample grid: segments that cross a single
/// sub-row, as most pieces of a curve do, are already single crossings.
struct Outline {
  ByRow<Crossing> crossings;
  ByRow<Edge> edges;
};

/// The outline of `path` scaled by `scale`, curves split into 16 segments.
Outline OutlineOf(const geometry::Path& path, int64_t scale, const Grid& grid);

}

#endif
