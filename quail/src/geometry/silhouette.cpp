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
    const int64_t lhs = (px - ax) * (by - ay);
    const int64_t rhs = (bx - ax) * (py - ay);
    if ((by > ay) ? lhs < rhs : lhs > rhs) {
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
  if (static_cast<int>(spec.fit) > static_cast<int>(SilhouetteFit::kSeamless)) {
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
