/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/pattern_styles.h"

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <vector>

#include "geometry/fixed_trig.h"
#include "geometry/shapes.h"

namespace quail::geometry {
namespace {

/// Spacing of samples along a line.
constexpr int64_t kStep = kUnit / 8;
/// Most samples one straight ribbon segment may stand for (2 modules).
constexpr std::size_t kMaxSpan = 16;
/// Farthest a dropped point may lie from the segment that replaces it,
/// in units (0.6 percent of a module).
constexpr int64_t kTolerance = 6;
/// A turn over 2 pi, times 1000.
constexpr int64_t kTurnPerRadian1000 = 10430378;
/// 2 pi, times 1000000.
constexpr int64_t kTwoPi1000000 = 6283185;
/// 1 / sqrt 2 in Q16.
constexpr int64_t kInvSqrt2Q16 = 46341;
/// Where the ease towards a neighbouring module starts, and its width,
/// in units from the middle of a module: 0.35 and 0.3 module.
constexpr int64_t kEaseFrom = (kUnit * 35) / 100;
constexpr int64_t kEaseWidth = (kUnit * 30) / 100;
constexpr int64_t kQ10 = 1024;
/// Radius over which the rosette's wobble grows from nothing.
constexpr int64_t kRosetteFadeIn = int64_t{3} * kUnit;

/// One point of a line. `delta` is the distance to the next line along
/// the unit direction (cross_x, cross_y), in Q30.
struct Sample {
  int64_t x;
  int64_t y;
  int64_t delta;
  int64_t cross_x;
  int64_t cross_y;
};

/// The two sides of a ribbon at one sample, and its half width.
struct Edge {
  int64_t lx;
  int64_t ly;
  int64_t rx;
  int64_t ry;
  int64_t half;
};

/// The whole part of the square root of `v`. The floating point root of a
/// 53 bit integer is off by less than one, so checking both neighbours makes
/// it exact on every platform.
int64_t ISqrt(int64_t v) {
  if (v <= 0) {
    return 0;
  }
  auto root = static_cast<int64_t>(std::sqrt(static_cast<double>(v)));
  while (root * root > v) {
    --root;
  }
  while ((root + 1) * (root + 1) <= v) {
    ++root;
  }
  return root;
}

/// The cell that holds coordinate `v`, rounded down.
int64_t FloorCell(int64_t v) {
  return v >= 0 ? v / kUnit : -((-v + kUnit - 1) / kUnit);
}

int64_t At(const std::vector<uint8_t>& mask, const PatternCanvas& c, int64_t x,
           int64_t y) {
  if (x < 0 || y < 0 || x >= c.cells || y >= c.cells) {
    return 0;
  }
  return mask[(static_cast<std::size_t>(y) *
               static_cast<std::size_t>(c.cells)) +
              static_cast<std::size_t>(x)];
}

int64_t AreaAt(const PatternCanvas& c, int64_t x, int64_t y) {
  return At(c.area, c, FloorCell(x), FloorCell(y));
}

/// The part of `half` a ribbon side may reach from (x, y) towards
/// (x + ox, y + oy), the side at full width: all of it when the side ends
/// in a cell the pattern draws in, else up to the first cell edge it
/// crosses, so no ribbon spills into a cell left free (ADR 0029).
int64_t Reach(const PatternCanvas& c, int64_t x, int64_t y, int64_t ox,
              int64_t oy, int64_t half) {
  if (AreaAt(c, x + ox, y + oy) != 0) {
    return half;
  }
  int64_t share = kQ10;
  const int64_t cx = FloorCell(x);
  const int64_t cy = FloorCell(y);
  if (ox != 0 && FloorCell(x + ox) != cx) {
    const int64_t edge = (ox > 0 ? cx + 1 : cx) * kUnit;
    share = std::min(share, ((edge - x) * kQ10) / ox);
  }
  if (oy != 0 && FloorCell(y + oy) != cy) {
    const int64_t edge = (oy > 0 ? cy + 1 : cy) * kUnit;
    share = std::min(share, ((edge - y) * kQ10) / oy);
  }
  return (half * share) / kQ10;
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
      if ((dx == 0 && dy == 0) || At(c.area, c, mx + dx, my + dy) != 0) {
        continue;
      }
      const int64_t gx = dx < 0 ? left : right;
      const int64_t gy = dy < 0 ? top : bottom;
      room = std::min(room, std::max(dx == 0 ? 0 : gx, dy == 0 ? 0 : gy));
    }
  }
  return room;
}

/// The darkness along one axis, Q10: the module's own, eased half way
/// towards the neighbour across its nearer edge in the last 0.15 module.
int64_t Axis(const PatternCanvas& c, int64_t own, int64_t mx, int64_t my,
             int64_t frac, bool horizontal) {
  const int64_t off = std::abs(frac - (kUnit / 2));
  if (off <= kEaseFrom) {
    return own * kQ10;
  }
  const int64_t ease = ((off - kEaseFrom) * kQ10) / kEaseWidth;
  const int64_t step = frac < kUnit / 2 ? -1 : 1;
  const int64_t other =
      horizontal ? At(c.ink, c, mx + step, my) : At(c.ink, c, mx, my + step);
  return (own * kQ10) + ((other - own) * ease);
}

int64_t Darkness(const PatternCanvas& c, int64_t x, int64_t y) {
  const int64_t mx = FloorCell(x);
  const int64_t my = FloorCell(y);
  const int64_t own = At(c.ink, c, mx, my);
  return (Axis(c, own, mx, my, x - (mx * kUnit), true) +
          Axis(c, own, mx, my, y - (my * kUnit), false)) /
         2;
}

int64_t Cover(const PatternSpec& spec, int64_t darkness) {
  return spec.light + (((spec.dark - spec.light) * darkness) / kQ10);
}

/// Adds lines as ribbons to the symbol or decoration path.
class LineSink {
 public:
  LineSink(const PatternSpec& spec, const PatternCanvas& canvas, Path& symbol,
           Path& decoration)
      : spec_(&spec),
        canvas_(&canvas),
        symbol_(&symbol),
        decoration_(&decoration) {}

  void Add(const std::vector<Sample>& line) {
    int64_t current = 0;
    run_.clear();
    for (std::size_t i = 0; i < line.size(); ++i) {
      const int64_t cell = AreaAt(*canvas_, line[i].x, line[i].y);
      if (cell == 0 && current == 0) {
        continue;
      }
      const Edge e = EdgeAt(line, i);
      const int64_t area = e.half > 0 ? cell : 0;
      if (area != current) {
        if (area != 0 && current != 0) {
          run_.push_back(e);
        }
        Flush(current);
        current = area;
      }
      if (current != 0) {
        run_.push_back(e);
      }
    }
    Flush(current);
  }

 private:
  [[nodiscard]] Edge EdgeAt(const std::vector<Sample>& line,
                            std::size_t i) const {
    const Sample& s = line[i];
    const Sample& a = line[i == 0 ? 0 : i - 1];
    const Sample& b = line[i + 1 < line.size() ? i + 1 : i];
    const int64_t tx = b.x - a.x;
    const int64_t ty = b.y - a.y;
    const int64_t len = ISqrt((tx * tx) + (ty * ty));
    if (len == 0) {
      return {.lx = s.x, .ly = s.y, .rx = s.x, .ry = s.y, .half = 0};
    }
    const int64_t nx = (ty * kOneQ30) / len;
    const int64_t ny = (-tx * kOneQ30) / len;
    const int64_t dot = std::abs(RoundQ30((nx * s.cross_x) + (ny * s.cross_y)));
    const int64_t spacing = RoundQ30(s.delta * dot);
    const int64_t half =
        (spacing * Cover(*spec_, Darkness(*canvas_, s.x, s.y))) / 2000;
    const int64_t ox = RoundQ30(nx * half);
    const int64_t oy = RoundQ30(ny * half);
    const int64_t left = Reach(*canvas_, s.x, s.y, ox, oy, half);
    const int64_t right = Reach(*canvas_, s.x, s.y, -ox, -oy, half);
    return {
        .lx = s.x + RoundQ30(nx * left),
        .ly = s.y + RoundQ30(ny * left),
        .rx = s.x - RoundQ30(nx * right),
        .ry = s.y - RoundQ30(ny * right),
        .half = half,
    };
  }

  /// Whether (px, py) lies within kTolerance of the line through a and b.
  static bool Near(int64_t ax, int64_t ay, int64_t bx, int64_t by, int64_t px,
                   int64_t py) {
    const int64_t dx = bx - ax;
    const int64_t dy = by - ay;
    const int64_t cross = (dx * (py - ay)) - (dy * (px - ax));
    return cross * cross <= kTolerance * kTolerance * ((dx * dx) + (dy * dy));
  }

  /// Whether one segment on each side of the ribbon, from sample `from` to
  /// sample `to`, stays within kTolerance of every sample between.
  [[nodiscard]] bool Straight(std::size_t from, std::size_t to) const {
    if (to - from > kMaxSpan) {
      return false;
    }
    const Edge& a = run_[from];
    const Edge& b = run_[to];
    for (std::size_t m = from + 1; m < to; ++m) {
      const Edge& e = run_[m];
      if (!Near(a.lx, a.ly, b.lx, b.ly, e.lx, e.ly) ||
          !Near(a.rx, a.ry, b.rx, b.ry, e.rx, e.ry)) {
        return false;
      }
    }
    return true;
  }

  void Flush(int64_t area) {
    if (run_.size() >= 2) {
      kept_.assign(1, run_.front());
      std::size_t from = 0;
      for (std::size_t to = 2; to < run_.size(); ++to) {
        if (!Straight(from, to)) {
          from = to - 1;
          kept_.push_back(run_[from]);
        }
      }
      kept_.push_back(run_.back());
      Path& path = area == 1 ? *symbol_ : *decoration_;
      path.MoveTo(static_cast<int32_t>(kept_.front().lx),
                  static_cast<int32_t>(kept_.front().ly), 0);
      for (const Edge& e : kept_) {
        path.LineTo(static_cast<int32_t>(e.lx), static_cast<int32_t>(e.ly));
      }
      for (std::size_t i = kept_.size(); i > 0; --i) {
        const Edge& e = kept_[i - 1];
        path.LineTo(static_cast<int32_t>(e.rx), static_cast<int32_t>(e.ry));
      }
      path.Close();
    }
    run_.clear();
  }

  const PatternSpec* spec_;
  const PatternCanvas* canvas_;
  Path* symbol_;
  Path* decoration_;
  std::vector<Edge> run_;
  /// The samples of a run that stay corners of its ribbon.
  std::vector<Edge> kept_;
};

int32_t AngleStep(int64_t r) {
  const int64_t radius = std::max<int64_t>(r, kUnit / 4);
  return static_cast<int32_t>(
      std::max<int64_t>(1, (kStep * kTurnPerRadian1000) / (radius * 1000)));
}

Sample Polar(const PatternCanvas& c, int64_t r, int32_t a, int64_t delta) {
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

void Spiral(const PatternSpec& spec, const PatternCanvas& c, LineSink& sink) {
  const int64_t p = spec.pitch;
  const int64_t reach = Reach(c, p);
  std::vector<Sample> line;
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
void Rounds(const PatternCanvas& c, int64_t rounds, Radius at, LineSink& sink) {
  std::vector<Sample> line;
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
                LineSink& sink) {
  const int64_t p = spec.pitch;
  Rounds(
      c, Reach(c, p) / p,
      [p](int64_t k, int32_t) { return Polar2{.r = k * p, .delta = p}; }, sink);
}

void Mandala(const PatternSpec& spec, const PatternCanvas& c, LineSink& sink) {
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
void Rosette(const PatternSpec& spec, const PatternCanvas& c, LineSink& sink) {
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
               LineSink& sink) {
  const int64_t p = spec.pitch;
  constexpr int64_t kA = (kUnit * 45) / 100;
  const int64_t side = int64_t{c.cells} * kUnit;
  std::vector<Sample> line;
  for (int64_t k = -2; (k * p) - kA <= side + p; ++k) {
    line.clear();
    for (int64_t x = -kStep; x <= side + kStep; x += kStep) {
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
void OpArt(const PatternSpec& spec, const PatternCanvas& c, LineSink& sink) {
  const int64_t p = spec.pitch;
  constexpr int64_t kA = (kUnit * 6) / 10;
  constexpr int64_t kSlope =
      ((kA * kOneQ30) / (int64_t{9} * kUnit)) * kTwoPi1000000 / 1000000;
  const int64_t side = int64_t{c.cells} * kUnit;
  std::vector<Sample> line;
  for (int64_t k = -(kA / p) - 2; (k * p) - kA <= side + p; ++k) {
    line.clear();
    for (int64_t y = -kStep; y <= side + kStep; y += kStep) {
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
  LineSink sink(spec, canvas, symbol, decoration);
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
