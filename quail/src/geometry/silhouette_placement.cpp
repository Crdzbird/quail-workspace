/* SPDX-License-Identifier: Apache-2.0 */
#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <vector>

#include "encoder/cell_index.h"
#include "geometry/silhouette.h"

namespace quail::geometry {
namespace {

/// Cells per side of the grid the widest square is searched on.
constexpr int32_t kGrid = 128;

/// Which grid cells have all four corners inside the outline.
std::vector<uint8_t> InsideCells(const SilhouetteSpec& spec) {
  const std::size_t n = kGrid + 1;
  std::vector<uint8_t> corner(n * n);
  for (int32_t y = 0; y <= kGrid; ++y) {
    for (int32_t x = 0; x <= kGrid; ++x) {
      corner[CellIndex(x, y, kGrid + 1)] =
          ShapeContains(spec, x, y, kGrid) ? 1 : 0;
    }
  }
  const auto at = [&](int32_t x, int32_t y) {
    return corner[CellIndex(x, y, kGrid + 1)];
  };
  std::vector<uint8_t> cells(static_cast<std::size_t>(kGrid) * kGrid);
  for (int32_t y = 0; y < kGrid; ++y) {
    for (int32_t x = 0; x < kGrid; ++x) {
      cells[CellIndex(x, y, kGrid)] =
          (at(x, y) != 0 && at(x + 1, y) != 0 && at(x, y + 1) != 0 &&
           at(x + 1, y + 1) != 0)
              ? 1
              : 0;
    }
  }
  return cells;
}

/// The largest square of grid cells whose corners all lie inside the
/// outline: its top-left cell and side, preferring the one nearest the
/// grid's centre among equals.
std::array<int32_t, 3> WidestCells(const SilhouetteSpec& spec) {
  const std::vector<uint8_t> inside = InsideCells(spec);
  std::vector<int32_t> run(static_cast<std::size_t>(kGrid) * kGrid, 0);
  std::array<int32_t, 3> best = {0, 0, 0};
  int64_t best_distance = 0;
  for (int32_t y = 0; y < kGrid; ++y) {
    for (int32_t x = 0; x < kGrid; ++x) {
      const auto i = CellIndex(x, y, kGrid);
      if (inside[i] == 0) {
        continue;
      }
      const int32_t up = y > 0 ? run[i - kGrid] : 0;
      const int32_t left = x > 0 ? run[i - 1] : 0;
      const int32_t diag = x > 0 && y > 0 ? run[i - kGrid - 1] : 0;
      run[i] = 1 + std::min({up, left, diag});
      const int32_t s = run[i];
      const int64_t cx = (2 * (x + 1)) - s - kGrid;
      const int64_t cy = (2 * (y + 1)) - s - kGrid;
      const int64_t distance = (cx * cx) + (cy * cy);
      if (s > best[2] || (s == best[2] && distance < best_distance)) {
        best = {x + 1 - s, y + 1 - s, s};
        best_distance = distance;
      }
    }
  }
  return best;
}

/// Whether the square of `inner` cells at (x0, y0) lies inside the outline
/// drawn over `span` cells.
bool SquareInside(const SilhouetteSpec& spec, int32_t span, int32_t x0,
                  int32_t y0, int32_t inner) {
  for (int32_t i = 0; i <= inner; ++i) {
    const std::array<std::array<int64_t, 2>, 4> points = {
        {
            {x0 + i, y0},
            {x0 + i, y0 + inner},
            {x0, y0 + i},
            {x0 + inner, y0 + i},
        },
    };
    for (const auto& q : points) {
      if (!ShapeContains(spec, q[0], q[1], span)) {
        return false;
      }
    }
  }
  return true;
}

}

int32_t SilhouetteMargin(const SilhouetteSpec& spec, int32_t side,
                         int32_t inner) {
  if (spec.kind == SilhouetteKind::kSquare) {
    return 0;
  }
  const auto fits = [&](int32_t margin) {
    const int32_t span = side + (2 * margin);
    const int32_t at = (span - inner) / 2;
    return SquareInside(spec, span, at, at, inner);
  };
  int32_t lo = 0;
  int32_t hi = 4 * side;
  if (!fits(hi)) {
    return -1;
  }
  while (lo < hi) {
    const int32_t mid = (lo + hi) / 2;
    if (fits(mid)) {
      hi = mid;
    } else {
      lo = mid + 1;
    }
  }
  return lo;
}

Placement CentredPlacement(const SilhouetteSpec& spec, int32_t side,
                           int32_t inner) {
  const int32_t margin = SilhouetteMargin(spec, side, inner);
  if (margin < 0) {
    return {};
  }
  const int32_t at = margin + ((side - inner) / 2);
  return {.span = side + (2 * margin), .x = at, .y = at};
}

Placement PlaceWidest(const SilhouetteSpec& spec, int32_t inner) {
  const auto [gx, gy, gs] = WidestCells(spec);
  if (gs == 0 || inner <= 0) {
    return {};
  }
  const int32_t first = ((inner * kGrid) + gs - 1) / gs;
  for (int32_t span = std::max(first, inner); span <= first + (4 * inner);
       ++span) {
    const int64_t twice_x = ((2 * static_cast<int64_t>(gx)) + gs) * span;
    const int64_t twice_y = ((2 * static_cast<int64_t>(gy)) + gs) * span;
    const auto x = static_cast<int32_t>(((twice_x / kGrid) - inner) / 2);
    const auto y = static_cast<int32_t>(((twice_y / kGrid) - inner) / 2);
    if (x >= 0 && y >= 0 && x + inner <= span && y + inner <= span &&
        SquareInside(spec, span, x, y, inner)) {
      return {.span = span, .x = x, .y = y};
    }
  }
  return {};
}

}
