/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/silhouette.h"

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <ranges>
#include <vector>

#include "geometry/shapes.h"

namespace quail::geometry {
namespace {

int64_t Abs(int64_t v) { return v < 0 ? -v : v; }

int64_t PowerQ16(int64_t u, int32_t n) {
  int64_t v = kShapeOne;
  for (int32_t i = 0; i < n; ++i) {
    v = ((v * u) + (kShapeOne / 2)) / kShapeOne;
  }
  return v;
}

bool InCircle(int64_t nx, int64_t ny, int64_t den) {
  const int64_t dx = (2 * nx) - den;
  const int64_t dy = (2 * ny) - den;
  return (dx * dx) + (dy * dy) <= den * den;
}

int64_t Excess(int64_t v, int64_t r, int64_t d) {
  if (v < r) {
    return r - v;
  }
  return v > d - r ? v - (d - r) : 0;
}

bool InRounded(int64_t nx, int64_t ny, int64_t den, int32_t param) {
  const int64_t d = den * 2000;
  const int64_t r = static_cast<int64_t>(param) * den;
  const int64_t x = nx * 2000;
  const int64_t y = ny * 2000;
  if (x < 0 || y < 0 || x > d || y > d) {
    return false;
  }
  const int64_t ex = Excess(x, r, d);
  const int64_t ey = Excess(y, r, d);
  return (ex * ex) + (ey * ey) <= r * r;
}

bool InSquircle(int64_t nx, int64_t ny, int64_t den, int32_t n) {
  const int64_t u = (Abs((2 * nx) - den) * kShapeOne) / den;
  const int64_t v = (Abs((2 * ny) - den) * kShapeOne) / den;
  if (u > kShapeOne || v > kShapeOne) {
    return false;
  }
  return PowerQ16(u, n) + PowerQ16(v, n) <= kShapeOne;
}

/// The magnitude of a product of two values under 2^63, in two words.
struct Wide {
  uint64_t hi;
  uint64_t lo;
};

Wide Multiply(uint64_t a, uint64_t b) {
  constexpr uint64_t kLow = 0xFFFFFFFFU;
  const uint64_t p00 = (a & kLow) * (b & kLow);
  const uint64_t p01 = (a & kLow) * (b >> 32U);
  const uint64_t p10 = (a >> 32U) * (b & kLow);
  const uint64_t p11 = (a >> 32U) * (b >> 32U);
  const uint64_t mid = (p00 >> 32U) + (p01 & kLow) + (p10 & kLow);
  return {
      .hi = p11 + (p01 >> 32U) + (p10 >> 32U) + (mid >> 32U),
      .lo = (mid << 32U) | (p00 & kLow),
  };
}

/// Whether a * b < c * d, exactly: the products of large outlines need
/// more than 64 bits (ADR 0028).
bool ProductLess(int64_t a, int64_t b, int64_t c, int64_t d) {
  const bool left_negative = a != 0 && b != 0 && ((a < 0) != (b < 0));
  const bool right_negative = c != 0 && d != 0 && ((c < 0) != (d < 0));
  if (left_negative != right_negative) {
    return left_negative;
  }
  const Wide l =
      Multiply(static_cast<uint64_t>(Abs(a)), static_cast<uint64_t>(Abs(b)));
  const Wide r =
      Multiply(static_cast<uint64_t>(Abs(c)), static_cast<uint64_t>(Abs(d)));
  if (l.hi == r.hi && l.lo == r.lo) {
    return false;
  }
  const bool smaller = l.hi != r.hi ? l.hi < r.hi : l.lo < r.lo;
  return left_negative ? !smaller : smaller;
}

bool InPolygon(const std::vector<int32_t>& p, int64_t nx, int64_t ny,
               int64_t den) {
  const std::size_t count = p.size() / 2;
  const int64_t px = nx * kShapeOne;
  const int64_t py = ny * kShapeOne;
  bool inside = false;
  for (std::size_t i = 0, j = count - 1; i < count; j = i++) {
    const int64_t ax = p[2 * i] * den;
    const int64_t ay = p[(2 * i) + 1] * den;
    const int64_t bx = p[2 * j] * den;
    const int64_t by = p[(2 * j) + 1] * den;
    if ((ay > py) == (by > py)) {
      continue;
    }
    const bool left = (by > ay)
                          ? ProductLess(px - ax, by - ay, bx - ax, py - ay)
                          : ProductLess(bx - ax, py - ay, px - ax, by - ay);
    if (left) {
      inside = !inside;
    }
  }
  return inside;
}

bool Fits(const SilhouetteSpec& spec, int32_t span, int32_t inner) {
  const int32_t o = (span - inner) / 2;
  for (int32_t i = 0; i <= inner; ++i) {
    const std::array<std::array<int64_t, 2>, 4> points = {
        {
            {o + i, o},
            {o + i, o + inner},
            {o, o + i},
            {o + inner, o + i},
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

int64_t SquircleY(int64_t u, int32_t n) {
  int64_t lo = 0;
  int64_t hi = kShapeOne;
  while (lo < hi) {
    const int64_t mid = (lo + hi + 1) / 2;
    if (PowerQ16(u, n) + PowerQ16(mid, n) <= kShapeOne) {
      lo = mid;
    } else {
      hi = mid - 1;
    }
  }
  return lo;
}

std::vector<std::array<int64_t, 2>> QuarterSquircle(int32_t n) {
  constexpr int kSteps = 24;
  std::vector<std::array<int64_t, 2>> above;
  std::vector<std::array<int64_t, 2>> below;
  for (int s = 0; s <= kSteps; ++s) {
    const int64_t u = (static_cast<int64_t>(s) * kShapeOne) / kSteps;
    const int64_t v = SquircleY(u, n);
    if (u > v) {
      break;
    }
    above.push_back({u, v});
    below.push_back({v, u});
  }
  for (const auto& p : std::views::reverse(below)) {
    above.push_back(p);
  }
  return above;
}

void AddSquircle(Path& path, int32_t cx, int32_t cy, int32_t half, int32_t n) {
  const auto quarter = QuarterSquircle(n);
  const auto at = [&](int64_t q) {
    return static_cast<int32_t>((q * half) / kShapeOne);
  };
  const std::array<std::array<int, 3>, 4> quadrants = {
      {{1, 1, 0}, {1, -1, 1}, {-1, -1, 0}, {-1, 1, 1}},
  };
  bool first = true;
  for (const auto& [sx, sy, reverse] : quadrants) {
    for (std::size_t k = 0; k < quarter.size(); ++k) {
      const auto& q = quarter.at(reverse == 1 ? quarter.size() - 1 - k : k);
      const int32_t x = cx + (sx * at(q[0]));
      const int32_t y = cy + (sy * at(q[1]));
      if (first) {
        path.MoveTo(x, y, 0);
        first = false;
      } else {
        path.LineTo(x, y);
      }
    }
  }
  path.Close();
}
}

bool ValidSilhouette(const SilhouetteSpec& spec) {
  if (static_cast<int>(spec.fit) > static_cast<int>(SilhouetteFit::kSeamless) ||
      static_cast<int>(spec.placement) >
          static_cast<int>(SilhouettePlacement::kWidest)) {
    return false;
  }
  switch (spec.kind) {
    case SilhouetteKind::kSquare:
    case SilhouetteKind::kCircle:
      return spec.points.empty();
    case SilhouetteKind::kRoundedSquare:
      return spec.points.empty() && spec.param >= 0 && spec.param <= 1000;
    case SilhouetteKind::kSquircle:
      return spec.points.empty() &&
             (spec.param == 4 || spec.param == 6 || spec.param == 8);
    case SilhouetteKind::kPolygon:
      break;
  }
  const std::size_t n = spec.points.size();
  if (n % 2 != 0 || n < 6 ||
      n > static_cast<std::size_t>(kMaxOutlinePoints) * 2) {
    return false;
  }
  return std::ranges::all_of(
      spec.points, [](int32_t v) { return v >= 0 && v <= kShapeOne; });
}

bool ShapeContains(const SilhouetteSpec& spec, int64_t nx, int64_t ny,
                   int64_t den) {
  if (nx < 0 || ny < 0 || nx > den || ny > den) {
    return false;
  }
  switch (spec.kind) {
    case SilhouetteKind::kSquare:
      return true;
    case SilhouetteKind::kCircle:
      return InCircle(nx, ny, den);
    case SilhouetteKind::kRoundedSquare:
      return InRounded(nx, ny, den, spec.param);
    case SilhouetteKind::kSquircle:
      return InSquircle(nx, ny, den, spec.param);
    case SilhouetteKind::kPolygon:
      break;
  }
  return InPolygon(spec.points, nx, ny, den);
}

int32_t SilhouetteMargin(const SilhouetteSpec& spec, int32_t side,
                         int32_t inner) {
  if (spec.kind == SilhouetteKind::kSquare) {
    return 0;
  }
  int32_t lo = 0;
  int32_t hi = 4 * side;
  if (!Fits(spec, side + (2 * hi), inner)) {
    return -1;
  }
  while (lo < hi) {
    const int32_t mid = (lo + hi) / 2;
    if (Fits(spec, side + (2 * mid), inner)) {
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

namespace {

constexpr int32_t kGrid = 128;

/// The largest square of grid cells whose corners all lie inside the
/// outline: its top-left cell and side, preferring the one nearest the
/// grid's centre among equals.
/// Which grid cells have all four corners inside the outline.
std::vector<uint8_t> InsideCells(const SilhouetteSpec& spec) {
  const std::size_t n = kGrid + 1;
  std::vector<uint8_t> corner(n * n);
  for (int32_t y = 0; y <= kGrid; ++y) {
    for (int32_t x = 0; x <= kGrid; ++x) {
      corner[(static_cast<std::size_t>(y) * n) + static_cast<std::size_t>(x)] =
          ShapeContains(spec, x, y, kGrid) ? 1 : 0;
    }
  }
  const auto at = [&](int32_t x, int32_t y) {
    return corner[(static_cast<std::size_t>(y) * n) +
                  static_cast<std::size_t>(x)];
  };
  std::vector<uint8_t> cells(static_cast<std::size_t>(kGrid) * kGrid);
  for (int32_t y = 0; y < kGrid; ++y) {
    for (int32_t x = 0; x < kGrid; ++x) {
      cells[(static_cast<std::size_t>(y) * kGrid) +
            static_cast<std::size_t>(x)] =
          (at(x, y) != 0 && at(x + 1, y) != 0 && at(x, y + 1) != 0 &&
           at(x + 1, y + 1) != 0)
              ? 1
              : 0;
    }
  }
  return cells;
}

std::array<int32_t, 3> WidestCells(const SilhouetteSpec& spec) {
  const std::vector<uint8_t> inside = InsideCells(spec);
  std::vector<int32_t> run(static_cast<std::size_t>(kGrid) * kGrid, 0);
  std::array<int32_t, 3> best = {0, 0, 0};
  int64_t best_distance = 0;
  for (int32_t y = 0; y < kGrid; ++y) {
    for (int32_t x = 0; x < kGrid; ++x) {
      const auto i =
          (static_cast<std::size_t>(y) * kGrid) + static_cast<std::size_t>(x);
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

void AddOutline(Path& path, const SilhouetteSpec& spec, int32_t x0, int32_t y0,
                int32_t size) {
  const int32_t half = size / 2;
  switch (spec.kind) {
    case SilhouetteKind::kSquare:
      AddRoundedRect(path, x0, y0, x0 + size, y0 + size, {0, 0, 0, 0}, 0);
      return;
    case SilhouetteKind::kCircle:
      AddCircle(path, x0 + half, y0 + half, half, 0);
      return;
    case SilhouetteKind::kRoundedSquare: {
      const auto r = static_cast<int32_t>(
          (static_cast<int64_t>(spec.param) * size) / 2000);
      AddRoundedRect(path, x0, y0, x0 + size, y0 + size, {r, r, r, r}, 0);
      return;
    }
    case SilhouetteKind::kSquircle:
      AddSquircle(path, x0 + half, y0 + half, half, spec.param);
      return;
    case SilhouetteKind::kPolygon:
      break;
  }
  for (std::size_t i = 0; i + 1 < spec.points.size(); i += 2) {
    const auto x = static_cast<int32_t>(
        x0 + ((static_cast<int64_t>(spec.points[i]) * size) / kShapeOne));
    const auto y = static_cast<int32_t>(
        y0 + ((static_cast<int64_t>(spec.points[i + 1]) * size) / kShapeOne));
    if (i == 0) {
      path.MoveTo(x, y, 0);
    } else {
      path.LineTo(x, y);
    }
  }
  path.Close();
}

}
