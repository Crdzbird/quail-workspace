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
