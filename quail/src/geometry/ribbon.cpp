/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/ribbon.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <vector>

#include "geometry/fixed_trig.h"

namespace quail::geometry {
namespace {

/// Most samples one straight ribbon segment may stand for (2 modules).
constexpr std::size_t kMaxSpan = 16;
/// Farthest a dropped point may lie from the segment that replaces it,
/// in units (0.6 percent of a module).
constexpr int64_t kTolerance = 6;

/// The part of `half` a ribbon side may reach from (x, y) towards
/// (x + ox, y + oy), the side at full width: all of it when the side ends
/// in a cell the pattern draws in, else up to the first cell edge it
/// crosses, so no ribbon spills into a cell left free (ADR 0029).
int64_t Reach(const PatternCanvas& c, int64_t x, int64_t y, int64_t ox,
              int64_t oy, int64_t half) {
  if (AreaAt(c, x + ox, y + oy) != 0) {
    return half;
  }
  int64_t share = kOneQ10;
  const int64_t cx = FloorCell(x);
  const int64_t cy = FloorCell(y);
  if (ox != 0 && FloorCell(x + ox) != cx) {
    const int64_t edge = (ox > 0 ? cx + 1 : cx) * kUnit;
    share = std::min(share, ((edge - x) * kOneQ10) / ox);
  }
  if (oy != 0 && FloorCell(y + oy) != cy) {
    const int64_t edge = (oy > 0 ? cy + 1 : cy) * kUnit;
    share = std::min(share, ((edge - y) * kOneQ10) / oy);
  }
  return (half * share) / kOneQ10;
}

/// Whether (px, py) lies within kTolerance of the line through a and b.
bool Near(int64_t ax, int64_t ay, int64_t bx, int64_t by, int64_t px,
          int64_t py) {
  const int64_t dx = bx - ax;
  const int64_t dy = by - ay;
  const int64_t cross = (dx * (py - ay)) - (dy * (px - ax));
  return cross * cross <= kTolerance * kTolerance * ((dx * dx) + (dy * dy));
}

}

void RibbonSink::Add(const std::vector<LineSample>& line) {
  int64_t current = 0;
  run_.clear();
  for (std::size_t i = 0; i < line.size(); ++i) {
    const int64_t cell = AreaAt(*canvas_, line[i].x, line[i].y);
    if (cell == 0 && current == 0) {
      continue;
    }
    const Sides e = SidesAt(line, i);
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

RibbonSink::Sides RibbonSink::SidesAt(const std::vector<LineSample>& line,
                                      std::size_t i) const {
  const LineSample& s = line[i];
  const LineSample& a = line[i == 0 ? 0 : i - 1];
  const LineSample& b = line[i + 1 < line.size() ? i + 1 : i];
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

bool RibbonSink::Straight(std::size_t from, std::size_t to) const {
  if (to - from > kMaxSpan) {
    return false;
  }
  const Sides& a = run_[from];
  const Sides& b = run_[to];
  for (std::size_t m = from + 1; m < to; ++m) {
    const Sides& e = run_[m];
    if (!Near(a.lx, a.ly, b.lx, b.ly, e.lx, e.ly) ||
        !Near(a.rx, a.ry, b.rx, b.ry, e.rx, e.ry)) {
      return false;
    }
  }
  return true;
}

void RibbonSink::Flush(int64_t area) {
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
    for (const Sides& e : kept_) {
      path.LineTo(static_cast<int32_t>(e.lx), static_cast<int32_t>(e.ly));
    }
    for (std::size_t i = kept_.size(); i > 0; --i) {
      const Sides& e = kept_[i - 1];
      path.LineTo(static_cast<int32_t>(e.rx), static_cast<int32_t>(e.ry));
    }
    path.Close();
  }
  run_.clear();
}

}
