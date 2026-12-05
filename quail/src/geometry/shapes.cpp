/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/shapes.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>

#include "geometry/fixed_trig.h"

namespace quail::geometry {
namespace {

constexpr int32_t kSquirclePoints = 128;
constexpr int32_t kLobePoints = 256;

/// sign(c) |c|^(1/3) for a Q30 value c, in Q30: the largest r whose cube,
/// truncated to Q30 after each product, is at most |c|.
int64_t SignedCubeRootQ30(int64_t c) {
  const int64_t v = c < 0 ? -c : c;
  int64_t lo = 0;
  int64_t hi = kOneQ30;
  while (lo < hi) {
    const int64_t mid = (lo + hi + 1) / 2;
    if ((((mid * mid) / kOneQ30) * mid) / kOneQ30 <= v) {
      lo = mid;
      continue;
    }
    hi = mid - 1;
  }
  return c < 0 ? -lo : lo;
}

}

void AddRoundedRect(Path& path, int32_t x0, int32_t y0, int32_t x1, int32_t y1,
                    const Radii& radii, uint16_t group) {
  const int32_t limit = std::min(x1 - x0, y1 - y0) / 2;
  const auto r = [&](std::size_t i) {
    return std::clamp(radii.at(i), 0, limit);
  };
  const int32_t tl = r(0);
  const int32_t tr = r(1);
  const int32_t br = r(2);
  const int32_t bl = r(3);
  path.MoveTo(x0 + tl, y0, group);
  path.LineTo(x1 - tr, y0);
  if (tr > 0) {
    path.CubicTo(x1 - tr + Kappa(tr), y0, x1, y0 + tr - Kappa(tr), x1, y0 + tr);
  }
  path.LineTo(x1, y1 - br);
  if (br > 0) {
    path.CubicTo(x1, y1 - br + Kappa(br), x1 - br + Kappa(br), y1, x1 - br, y1);
  }
  path.LineTo(x0 + bl, y1);
  if (bl > 0) {
    path.CubicTo(x0 + bl - Kappa(bl), y1, x0, y1 - bl + Kappa(bl), x0, y1 - bl);
  }
  path.LineTo(x0, y0 + tl);
  if (tl > 0) {
    path.CubicTo(x0, y0 + tl - Kappa(tl), x0 + tl - Kappa(tl), y0, x0 + tl, y0);
  }
  path.Close();
}

void AddCircle(Path& path, int32_t cx, int32_t cy, int32_t r, uint16_t group) {
  const int32_t k = Kappa(r);
  path.MoveTo(cx, cy - r, group);
  path.CubicTo(cx + k, cy - r, cx + r, cy - k, cx + r, cy);
  path.CubicTo(cx + r, cy + k, cx + k, cy + r, cx, cy + r);
  path.CubicTo(cx - k, cy + r, cx - r, cy + k, cx - r, cy);
  path.CubicTo(cx - r, cy - k, cx - k, cy - r, cx, cy - r);
  path.Close();
}

void AddDiamond(Path& path, int32_t cx, int32_t cy, int32_t half,
                uint16_t group) {
  path.MoveTo(cx, cy - half, group);
  path.LineTo(cx + half, cy);
  path.LineTo(cx, cy + half);
  path.LineTo(cx - half, cy);
  path.Close();
}

void AddSquircle(Path& path, int32_t cx, int32_t cy, int32_t half,
                 uint16_t group) {
  for (int32_t i = 0; i < kSquirclePoints; ++i) {
    const int32_t angle = i * (kTurn / kSquirclePoints);
    const auto x = static_cast<int32_t>(
        cx + RoundQ30(int64_t{half} * SignedCubeRootQ30(CosQ30(angle))));
    const auto y = static_cast<int32_t>(
        cy + RoundQ30(int64_t{half} * SignedCubeRootQ30(SinQ30(angle))));
    if (i == 0) {
      path.MoveTo(x, y, group);
      continue;
    }
    path.LineTo(x, y);
  }
  path.Close();
}

void AddLobes(Path& path, int32_t cx, int32_t cy, int32_t half, int32_t lobes,
              int32_t base, int32_t depth, uint16_t group) {
  for (int32_t i = 0; i < kLobePoints; ++i) {
    const int32_t angle = i * (kTurn / kLobePoints);
    const int64_t r =
        RoundQ30((int64_t{half} * ((int64_t{base} * kOneQ30) +
                                   (int64_t{depth} * CosQ30(angle * lobes)))) /
                 1000);
    const auto x = static_cast<int32_t>(cx + RoundQ30(r * CosQ30(angle)));
    const auto y = static_cast<int32_t>(cy + RoundQ30(r * SinQ30(angle)));
    if (i == 0) {
      path.MoveTo(x, y, group);
      continue;
    }
    path.LineTo(x, y);
  }
  path.Close();
}

Radii MirrorRadii(const Radii& radii, int group) {
  if (group == 1) {
    return {radii[1], radii[0], radii[3], radii[2]};
  }
  if (group == 2) {
    return {radii[3], radii[2], radii[1], radii[0]};
  }
  return radii;
}

}
