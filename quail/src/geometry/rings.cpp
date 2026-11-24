/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/rings.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <cstdlib>

#include "geometry/fixed_trig.h"

namespace quail::geometry {
namespace {

constexpr int32_t kHalfTurn = kTurn / 2;
constexpr int32_t kQuarterTurn = kTurn / 4;
/// A turn over 2 pi, times 1000.
constexpr int64_t kTurnPerRadian1000 = 10430378;

struct Point {
  int32_t x;
  int32_t y;
};

uint32_t Hash(uint32_t seed, uint32_t ring, uint32_t n) {
  uint32_t h = seed ^ (ring * 0x9E3779B1U) ^ (n * 0x85EBCA77U);
  h ^= h >> 16U;
  h *= 0x85EBCA6BU;
  h ^= h >> 13U;
  h *= 0xC2B2AE35U;
  h ^= h >> 16U;
  return h;
}

int32_t Angle(int64_t length, int64_t r) {
  return static_cast<int32_t>((length * kTurnPerRadian1000) / (r * 1000));
}

Point On(int32_t cx, int32_t cy, int64_t r, int32_t a) {
  return {
      .x = static_cast<int32_t>(cx + RoundQ30(r * CosQ30(a))),
      .y = static_cast<int32_t>(cy + RoundQ30(r * SinQ30(a))),
  };
}

/// Appends an arc around (cx, cy) of radius `r` from angle `a` turning by
/// `sweep` (either sign) as cubics of at most a quarter turn; the current
/// point is its start.
void Arc(Path& path, int32_t cx, int32_t cy, int64_t r, int32_t a,
         int32_t sweep) {
  const int32_t pieces = (std::abs(sweep) + kQuarterTurn - 1) / kQuarterTurn;
  for (int32_t i = 0; i < pieces; ++i) {
    const auto a0 = static_cast<int32_t>(a + ((int64_t{sweep} * i) / pieces));
    const auto a1 =
        static_cast<int32_t>(a + ((int64_t{sweep} * (i + 1)) / pieces));
    const int32_t quarter = (a1 - a0) / 4;
    const int64_t k = (4 * SinQ30(quarter) * kOneQ30) / (3 * CosQ30(quarter));
    const int64_t kr = RoundQ30(k * r);
    const Point p0 = On(cx, cy, r, a0);
    const Point p1 = On(cx, cy, r, a1);
    path.CubicTo(static_cast<int32_t>(p0.x - RoundQ30(kr * SinQ30(a0))),
                 static_cast<int32_t>(p0.y + RoundQ30(kr * CosQ30(a0))),
                 static_cast<int32_t>(p1.x + RoundQ30(kr * SinQ30(a1))),
                 static_cast<int32_t>(p1.y - RoundQ30(kr * CosQ30(a1))), p1.x,
                 p1.y);
  }
}

/// A dash along the ring of radius `r` from angle `a0` to `a1` with round
/// ends, wound with growing angle on the outside.
void Dash(Path& path, const RingSpec& s, int64_t r, int32_t a0, int32_t a1) {
  const int64_t half = s.stroke / 2;
  const Point start = On(s.cx, s.cy, r + half, a0);
  path.MoveTo(start.x, start.y, 0);
  Arc(path, s.cx, s.cy, r + half, a0, a1 - a0);
  const Point end = On(s.cx, s.cy, r, a1);
  Arc(path, end.x, end.y, half, a1, kHalfTurn);
  const Point inner = On(s.cx, s.cy, r - half, a1);
  path.LineTo(inner.x, inner.y);
  Arc(path, s.cx, s.cy, r - half, a1, a0 - a1);
  const Point begin = On(s.cx, s.cy, r, a0);
  Arc(path, begin.x, begin.y, half, a0 + kHalfTurn, kHalfTurn);
  path.Close();
}

/// Points tested on a circle around each sampled point of a dash.
constexpr int32_t kDiscPoints = 16;

/// Radius of the tested circle for a dash of half width `half`: the
/// polygon through its points holds the stroke's disc (1 / cos(pi / 16) is
/// under 1.02), and 32 units more cover the chords of a drawn squircle.
int64_t DiscRadius(int64_t half) { return half + ((half * 2) / 100) + 32; }

bool InOutline(const SilhouetteSpec& outline, const RingSpec& s, int64_t x,
               int64_t y) {
  return ShapeContains(outline, x - s.outline_at, y - s.outline_at,
                       s.outline_span);
}

/// Whether a vertex of a polygon outline lies within `radius` of (x, y),
/// where a concave corner could reach into the stroke between the tested
/// points.
bool NearVertex(const SilhouetteSpec& outline, const RingSpec& s, int64_t x,
                int64_t y, int64_t radius) {
  if (outline.kind != SilhouetteKind::kPolygon) {
    return false;
  }
  for (std::size_t i = 0; i + 1 < outline.points.size(); i += 2) {
    const int64_t dx =
        s.outline_at +
        ((outline.points[i] * int64_t{s.outline_span}) / kShapeOne) - x;
    const int64_t dy =
        s.outline_at +
        ((outline.points[i + 1] * int64_t{s.outline_span}) / kShapeOne) - y;
    if ((dx * dx) + (dy * dy) <= radius * radius) {
      return true;
    }
  }
  return false;
}

/// Units by which a sample must clear every polygon edge to skip the
/// tested circle: vertices are rounded down to whole units (under 1.5
/// units off) and the circle's points to the nearest unit (under 1), so
/// with this margin the circle and every vertex lie inside and away from
/// the sample, and both tests would pass anyway.
constexpr int64_t kClearMargin = 4;

/// Whether the segment from (ax, ay) to (bx, by) stays at least `radius`
/// from the origin, exactly.
bool SegmentClear(int64_t ax, int64_t ay, int64_t bx, int64_t by,
                  int64_t radius) {
  const int64_t ex = bx - ax;
  const int64_t ey = by - ay;
  const int64_t along = -((ax * ex) + (ay * ey));
  const int64_t length = (ex * ex) + (ey * ey);
  if (along <= 0) {
    return (ax * ax) + (ay * ay) >= radius * radius;
  }
  if (along >= length) {
    return (bx * bx) + (by * by) >= radius * radius;
  }
  const int64_t cross = (ax * by) - (ay * bx);
  return !ProductLess(cross, cross, radius * radius, length);
}

/// Whether every edge of a polygon outline, with its vertices placed as
/// NearVertex places them, stays at least `radius` from (x, y). Most
/// samples of a dash are far inside the outline; this one pass over the
/// edges spares them the tested circle (ADR 0028).
bool ClearOfEdges(const SilhouetteSpec& outline, const RingSpec& s, int64_t x,
                  int64_t y, int64_t radius) {
  const std::size_t n = outline.points.size() / 2;
  const auto at = [&](std::size_t i, std::size_t k, int64_t from) {
    return s.outline_at +
           ((outline.points[(2 * i) + k] * int64_t{s.outline_span}) /
            kShapeOne) -
           from;
  };
  for (std::size_t i = 0; i < n; ++i) {
    const std::size_t j = (i + 1) % n;
    if (!SegmentClear(at(i, 0, x), at(i, 1, y), at(j, 0, x), at(j, 1, y),
                      radius)) {
      return false;
    }
  }
  return true;
}

/// Whether the dash may cover angle `a` of the ring of radius `r`: the
/// centre line keeps half the stroke clear of the protected square, and
/// the whole round end drawn there stays inside the outline, so no dash
/// reaches past it (ADR 0028).
bool Keep(const SilhouetteSpec& outline, const RingSpec& s, int64_t r,
          int32_t a) {
  const int64_t dx = RoundQ30(r * CosQ30(a));
  const int64_t dy = RoundQ30(r * SinQ30(a));
  const int64_t reach = int64_t{s.clear} + (s.stroke / 2);
  if (std::max(std::abs(dx), std::abs(dy)) < reach) {
    return false;
  }
  const int64_t x = s.cx + dx;
  const int64_t y = s.cy + dy;
  if (!InOutline(outline, s, x, y)) {
    return false;
  }
  const int64_t radius = DiscRadius(s.stroke / 2);
  if (outline.kind == SilhouetteKind::kPolygon &&
      ClearOfEdges(outline, s, x, y, radius + kClearMargin)) {
    return true;
  }
  for (int32_t k = 0; k < kDiscPoints; ++k) {
    const int32_t turn = k * (kTurn / kDiscPoints);
    if (!InOutline(outline, s, x + RoundQ30(radius * CosQ30(turn)),
                   y + RoundQ30(radius * SinQ30(turn)))) {
      return false;
    }
  }
  return !NearVertex(outline, s, x, y, radius);
}

/// Adds the parts of the dash from `a0` to `a1` that Keep allows.
void AddCut(Path& path, const SilhouetteSpec& outline, const RingSpec& s,
            int64_t r, int32_t a0, int32_t a1) {
  const int32_t step = std::max<int32_t>(8, Angle(kUnit / 4, r));
  bool open = false;
  int32_t first = a0;
  int32_t last = a0;
  for (int32_t a = a0;; a = std::min(a + step, a1)) {
    const bool keep = Keep(outline, s, r, a);
    if (keep && !open) {
      first = a;
    }
    if (!keep && open) {
      Dash(path, s, r, first, last);
    }
    open = keep;
    last = keep ? a : last;
    if (a == a1) {
      break;
    }
  }
  if (open) {
    Dash(path, s, r, first, last);
  }
}

void AddRing(Path& path, const SilhouetteSpec& outline, const RingSpec& s,
             int64_t r, uint32_t ring) {
  const int64_t w = s.stroke;
  uint32_t n = 0;
  const auto start = static_cast<int32_t>(Hash(s.seed, ring, n++) % kTurn);
  const int32_t cap = Angle(w / 2, r);
  const int32_t tail = Angle((w / 2) + (kUnit / 4), r);
  int32_t cursor = 0;
  for (;;) {
    const uint32_t h = Hash(s.seed, ring, n++);
    const int64_t length =
        h % 10U < 3U ? 0 : (kUnit / 2) + ((h / 10U) % ((kUnit * 9) / 2));
    const int32_t a0 = cursor + cap;
    const int32_t a1 = a0 + Angle(length, r);
    if (a1 + tail > kTurn) {
      break;
    }
    AddCut(path, outline, s, r, start + a0, start + a1);
    const int64_t gap = w + (kUnit / 4) + (Hash(s.seed, ring, n++) % kUnit);
    cursor = a1 + cap + Angle(gap, r);
  }
}

}

void AddRings(Path& path, const SilhouetteSpec& outline, const RingSpec& spec) {
  const int64_t half = spec.stroke / 2;
  const int64_t far_x = std::max(spec.cx, spec.canvas - spec.cx);
  const int64_t far_y = std::max(spec.cy, spec.canvas - spec.cy);
  const int64_t far = (far_x * far_x) + (far_y * far_y);
  for (int64_t k = 1;; ++k) {
    const int64_t r = k * kUnit;
    if ((r - half) * (r - half) > far) {
      break;
    }
    if (r >= spec.clear + half) {
      AddRing(path, outline, spec, r, static_cast<uint32_t>(k));
    }
  }
}

int32_t RingMargin(int32_t band) { return ((band * 1000) + 1413) / 1414; }

}
