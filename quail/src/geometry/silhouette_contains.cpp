/* SPDX-License-Identifier: Apache-2.0 */
#include <cstddef>
#include <cstdint>
#include <vector>

#include "geometry/silhouette.h"

namespace quail::geometry {
namespace {

int64_t Abs(int64_t v) { return v < 0 ? -v : v; }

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

}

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

namespace {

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

}

int64_t PowerQ16(int64_t u, int32_t n) {
  int64_t v = kShapeOne;
  for (int32_t i = 0; i < n; ++i) {
    v = ((v * u) + (kShapeOne / 2)) / kShapeOne;
  }
  return v;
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

}
