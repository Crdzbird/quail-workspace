/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/pattern_styles.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <vector>

#include "geometry/fixed_trig.h"
#include "geometry/ribbon.h"
#include "geometry/shapes.h"

namespace quail::geometry {
namespace {

/// A turn over 2 pi, times 1000.
constexpr int64_t kTurnPerRadian1000 = 10430378;
/// 2 pi, times 1000000.
constexpr int64_t kTwoPi1000000 = 6283185;
/// 1 / sqrt 2 in Q16.
constexpr int64_t kInvSqrt2Q16 = 46341;
/// Radius over which the rosette's wobble grows from nothing.
constexpr int64_t kRosetteFadeIn = int64_t{3} * kUnit;

/// The angle between samples kSampleStep apart on a circle of radius `r`.
int32_t AngleStep(int64_t r) {
  const int64_t radius = std::max<int64_t>(r, kUnit / 4);
  return static_cast<int32_t>(std::max<int64_t>(
      1, (kSampleStep * kTurnPerRadian1000) / (radius * 1000)));
}

LineSample Polar(const PatternCanvas& c, int64_t r, int32_t a, int64_t delta) {
  const int64_t cos = CosQ30(a);
  const int64_t sin = SinQ30(a);
  return {
      .x = c.cx + RoundQ30(r * cos),
      .y = c.cy + RoundQ30(r * sin),
      .delta = delta,
      .cross_x = cos,
      .cross_y = sin,
  };
}

/// The distance from the centre to the farthest canvas corner, plus a
/// pitch.
int64_t Reach(const PatternCanvas& c, int64_t pitch) {
  const int64_t side = int64_t{c.cells} * kUnit;
  const int64_t fx = std::max(c.cx, side - c.cx);
  const int64_t fy = std::max(c.cy, side - c.cy);
  return ISqrt((fx * fx) + (fy * fy)) + pitch;
}

void Spiral(const PatternSpec& spec, const PatternCanvas& c, RibbonSink& sink) {
  const int64_t p = spec.pitch;
  const int64_t reach = Reach(c, p);
  std::vector<LineSample> line;
  for (int64_t turn = kTurn / 2;;) {
    const int64_t r = (p * turn) / kTurn;
    if (r > reach) {
      break;
    }
    line.push_back(Polar(c, r, static_cast<int32_t>(turn % kTurn), p));
    turn += AngleStep(r);
  }
  sink.Add(line);
}

/// Adds one closed line around the centre for each k, at the radius and
/// spacing `at` gives for k and an angle.
template <typename Radius>
void Rounds(const PatternCanvas& c, int64_t rounds, Radius at,
            RibbonSink& sink) {
  std::vector<LineSample> line;
  for (int64_t k = 1; k <= rounds; ++k) {
    line.clear();
    for (int32_t a = 0;;) {
      const auto [r, delta] = at(k, a);
      line.push_back(Polar(c, r, a, delta));
      if (a == kTurn) {
        break;
      }
      a = std::min(kTurn, a + AngleStep(r));
    }
    sink.Add(line);
  }
}

struct Polar2 {
  int64_t r;
  int64_t delta;
};

void Concentric(const PatternSpec& spec, const PatternCanvas& c,
                RibbonSink& sink) {
  const int64_t p = spec.pitch;
  Rounds(
      c, Reach(c, p) / p,
      [p](int64_t k, int32_t) { return Polar2{.r = k * p, .delta = p}; }, sink);
}

void Mandala(const PatternSpec& spec, const PatternCanvas& c,
             RibbonSink& sink) {
  const int64_t p = spec.pitch;
  Rounds(
      c, ((Reach(c, p) * 112) / 100 / p) + 1,
      [p](int64_t k, int32_t a) {
        const int64_t den = kOneQ30 + ((CosQ30(8 * a) * 12) / 100);
        return Polar2{
            .r = (k * p * kOneQ30) / den,
            .delta = (p * kOneQ30) / den,
        };
      },
      sink);
}

/// Rosette: r + B sin(13 a + r / 3 modules) = k p - A sin(9 a), solved
/// by fixed point iteration (a contraction, B / 3 modules < 1). A and B
/// grow from 0 over the first 3 modules of radius, so the centre is not a
/// knot.
void Rosette(const PatternSpec& spec, const PatternCanvas& c,
             RibbonSink& sink) {
  const int64_t p = spec.pitch;
  constexpr int64_t kA = (kUnit * 35) / 100;
  constexpr int64_t kB = kUnit / 4;
  const auto wobble = [](int64_t r) {
    return (r * kTurnPerRadian1000) / (int64_t{3} * kUnit * 1000);
  };
  Rounds(
      c, ((Reach(c, p) + kA + kB) / p) + 1,
      [p, wobble](int64_t k, int32_t a) {
        const int64_t fade = std::min<int64_t>(k * p, kRosetteFadeIn);
        const int64_t amp_a = (kA * fade) / kRosetteFadeIn;
        const int64_t amp_b = (kB * fade) / kRosetteFadeIn;
        const int64_t base = (k * p) - RoundQ30(amp_a * SinQ30(9 * a));
        int64_t r = base;
        for (int i = 0; i < 4; ++i) {
          const int64_t last = r;
          r = base - RoundQ30(amp_b * SinQ30(static_cast<int32_t>(
                                          (13 * int64_t{a}) + wobble(r))));
          if (r == last) {
            break;
          }
        }
        const int64_t slope =
            (amp_b *
             CosQ30(static_cast<int32_t>((13 * int64_t{a}) + wobble(r)))) /
            (int64_t{3} * kUnit);
        return Polar2{
            .r = std::max<int64_t>(r, 0),
            .delta = (p * kOneQ30) / (kOneQ30 + slope),
        };
      },
      sink);
}

void WaveLines(const PatternSpec& spec, const PatternCanvas& c,
               RibbonSink& sink) {
  const int64_t p = spec.pitch;
  constexpr int64_t kA = (kUnit * 45) / 100;
  const int64_t side = int64_t{c.cells} * kUnit;
  std::vector<LineSample> line;
  for (int64_t k = -2; (k * p) - kA <= side + p; ++k) {
    line.clear();
    for (int64_t x = -kSampleStep; x <= side + kSampleStep; x += kSampleStep) {
      const auto a = static_cast<int32_t>((x * kTurn) / (int64_t{6} * kUnit));
      line.push_back({
          .x = x,
          .y = (k * p) - RoundQ30(kA * SinQ30(a)),
          .delta = p,
          .cross_x = 0,
          .cross_y = kOneQ30,
      });
    }
    sink.Add(line);
  }
}

/// Op art: x + A sin(2 pi y / 5) cos(2 pi x / 9) = k p, solved for x by
/// fixed point iteration (a contraction, A 2 pi / 9 < 1).
void OpArt(const PatternSpec& spec, const PatternCanvas& c, RibbonSink& sink) {
  const int64_t p = spec.pitch;
  constexpr int64_t kA = (kUnit * 6) / 10;
  constexpr int64_t kSlope =
      ((kA * kOneQ30) / (int64_t{9} * kUnit)) * kTwoPi1000000 / 1000000;
  const int64_t side = int64_t{c.cells} * kUnit;
  std::vector<LineSample> line;
  for (int64_t k = -(kA / p) - 2; (k * p) - kA <= side + p; ++k) {
    line.clear();
    for (int64_t y = -kSampleStep; y <= side + kSampleStep; y += kSampleStep) {
      const auto ay = static_cast<int32_t>((y * kTurn) / (int64_t{5} * kUnit));
      const int64_t wave = RoundQ30(kA * SinQ30(ay));
      int64_t x = k * p;
      for (int i = 0; i < 5; ++i) {
        const auto ax =
            static_cast<int32_t>((x * kTurn) / (int64_t{9} * kUnit));
        const int64_t last = x;
        x = (k * p) - RoundQ30(wave * CosQ30(ax));
        if (x == last) {
          break;
        }
      }
      const auto ax = static_cast<int32_t>((x * kTurn) / (int64_t{9} * kUnit));
      const int64_t slope =
          -RoundQ30(RoundQ30(SinQ30(ay) * SinQ30(ax)) * kSlope);
      line.push_back({
          .x = x,
          .y = y,
          .delta = (p * kOneQ30) / (kOneQ30 + slope),
          .cross_x = kOneQ30,
          .cross_y = 0,
      });
    }
    sink.Add(line);
  }
}

/// Dots smaller than this radius are drawn as squares of the same area
/// (side r sqrt(pi)): 4 points instead of 13 where nobody can tell.
constexpr int64_t kSquareDotRadius = kUnit / 16;
/// Half of sqrt(pi), in thousandths.
constexpr int64_t kHalfSqrtPi1000 = 886;

void AddDot(Path& path, int64_t x, int64_t y, int64_t r) {
  if (r >= kSquareDotRadius) {
    AddCircle(path, static_cast<int32_t>(x), static_cast<int32_t>(y),
              static_cast<int32_t>(r), 0);
    return;
  }
  const auto h = static_cast<int32_t>((r * kHalfSqrtPi1000) / 1000);
  const auto cx = static_cast<int32_t>(x);
  const auto cy = static_cast<int32_t>(y);
  path.MoveTo(cx - h, cy - h, 0);
  path.LineTo(cx + h, cy - h);
  path.LineTo(cx + h, cy + h);
  path.LineTo(cx - h, cy + h);
  path.Close();
}

/// The largest radius a dot at (x, y) may have without reaching into a
/// neighbouring cell the pattern leaves free. Towards a corner cell the
/// larger of the two gaps keeps a circle and its small-dot square out.
int64_t DotRoom(const PatternCanvas& c, int64_t x, int64_t y, int64_t r) {
  const int64_t mx = FloorCell(x);
  const int64_t my = FloorCell(y);
  const int64_t left = x - (mx * kUnit);
  const int64_t top = y - (my * kUnit);
  const int64_t right = kUnit - left;
  const int64_t bottom = kUnit - top;
  int64_t room = r;
  for (int64_t dy = -1; dy <= 1; ++dy) {
    for (int64_t dx = -1; dx <= 1; ++dx) {
      if ((dx == 0 && dy == 0) || AreaOfCell(c, mx + dx, my + dy) != 0) {
        continue;
      }
      const int64_t gx = dx < 0 ? left : right;
      const int64_t gy = dy < 0 ? top : bottom;
      room = std::min(room, std::max(dx == 0 ? 0 : gx, dy == 0 ? 0 : gy));
    }
  }
  return room;
}

/// Halftone: a dot on every point of a grid turned 45 degrees with
/// neighbours a pitch apart, its radius the cover times half a diagonal.
void Halftone(const PatternSpec& spec, const PatternCanvas& c, Path& symbol,
              Path& decoration) {
  const int64_t q = (int64_t{spec.pitch} * kInvSqrt2Q16) / 65536;
  const int64_t n = ((int64_t{c.cells} * kUnit) / q) + 2;
  for (int64_t u = -n; u <= n; ++u) {
    for (int64_t v = -n; v <= n; ++v) {
      const int64_t x = c.cx + ((u - v) * q);
      const int64_t y = c.cy + ((u + v) * q);
      const int64_t area = AreaAt(c, x, y);
      if (area == 0) {
        continue;
      }
      const int64_t r =
          DotRoom(c, x, y, (Cover(spec, Darkness(c, x, y)) * q) / 1000);
      if (r > 0) {
        AddDot(area == 1 ? symbol : decoration, x, y, r);
      }
    }
  }
}

}

void AddPattern(const PatternSpec& spec, const PatternCanvas& canvas,
                Path& symbol, Path& decoration) {
  RibbonSink sink(spec, canvas, symbol, decoration);
  switch (spec.style) {
    case PatternStyle::kNone:
      return;
    case PatternStyle::kSpiral:
      Spiral(spec, canvas, sink);
      return;
    case PatternStyle::kConcentric:
      Concentric(spec, canvas, sink);
      return;
    case PatternStyle::kWaveLines:
      WaveLines(spec, canvas, sink);
      return;
    case PatternStyle::kRosette:
      Rosette(spec, canvas, sink);
      return;
    case PatternStyle::kMandala:
      Mandala(spec, canvas, sink);
      return;
    case PatternStyle::kOpArt:
      OpArt(spec, canvas, sink);
      return;
    case PatternStyle::kHalftone:
      Halftone(spec, canvas, symbol, decoration);
      return;
  }
}

}
