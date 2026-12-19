/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/canvas.h"

#include <cstddef>
#include <cstdint>
#include <vector>

#include "encoder/cell_index.h"
#include "geometry/silhouette.h"

namespace quail::geometry {
namespace {

using roles::Role;

void Mark(int32_t cells, std::vector<uint8_t>& mask, int32_t x, int32_t y) {
  mask[CellIndex(x, y, cells)] = 1;
}

uint32_t Mix(uint32_t h, uint32_t v) {
  h ^= v;
  h *= 16777619U;
  h ^= h >> 15U;
  return h;
}

uint32_t Finalize(uint32_t h) {
  h ^= h >> 16U;
  h *= 0x85EBCA6BU;
  h ^= h >> 13U;
  h *= 0xC2B2AE35U;
  h ^= h >> 16U;
  return h;
}

/// Whether the cell at (sx, sy) of the outline's square is inside the
/// outline: its centre with `by_centre` (seamless), else all four corners.
bool CellInside(const SilhouetteSpec& spec, int64_t sx, int64_t sy,
                int32_t span, bool by_centre) {
  if (by_centre) {
    return ShapeContains(spec, (2 * sx) + 1, (2 * sy) + 1, int64_t{2} * span);
  }
  return ShapeContains(spec, sx, sy, span) &&
         ShapeContains(spec, sx + 1, sy, span) &&
         ShapeContains(spec, sx, sy + 1, span) &&
         ShapeContains(spec, sx + 1, sy + 1, span);
}

/// Whether the pattern may draw over a symbol module of `role` (ADR 0029):
/// not over logo modules or a timing pattern drawn apart, and over finder
/// and alignment patterns only when asked or when they are drawn as data.
bool Patterned(Role role, bool hidden, const GeometryOptions& o) {
  const bool eyes = o.pattern.patterned_finders;
  switch (role) {
    case Role::kFinderFrame:
    case Role::kFinderBall:
    case Role::kAlignmentFrame:
    case Role::kAlignmentBall:
      return eyes || AsData(role, o);
    case Role::kSeparator:
      return eyes;
    case Role::kTiming:
      return o.timing_as_data;
    case Role::kData:
      return !hidden;
    case Role::kFormat:
    case Role::kVersion:
    case Role::kDarkModule:
      return true;
  }
  return false;
}

}

Canvas EmptyCanvas(int32_t side, Cell origin) {
  const std::vector<uint8_t> none(CellCount(side), 0);
  return {
      .cells = side,
      .origin = origin,
      .data = none,
      .timing = none,
      .decoration = none,
      .edge = none,
      .guard = none,
      .area = none,
  };
}

bool AsData(Role role, const GeometryOptions& o) {
  switch (role) {
    case Role::kFinderFrame:
      return o.finder_frame.shape == EyeShape::kAsData;
    case Role::kFinderBall:
      return o.finder_ball.shape == EyeShape::kAsData;
    case Role::kAlignmentFrame:
      return o.alignment_frame.shape == EyeShape::kAsData;
    case Role::kAlignmentBall:
      return o.alignment_ball.shape == EyeShape::kAsData;
    case Role::kTiming:
      return o.timing_as_data;
    case Role::kData:
    case Role::kFormat:
    case Role::kVersion:
    case Role::kDarkModule:
      return true;
    case Role::kSeparator:
      return false;
  }
  return false;
}

uint32_t ContentSeed(const encoder::QrCode& code, uint32_t seed) {
  uint32_t h = Mix(2166136261U, seed);
  for (const uint8_t m : code.modules) {
    h = Mix(h, m);
  }
  return h;
}

void MarkModules(Canvas& c, const encoder::QrCode& code,
                 const std::vector<roles::ModuleInfo>& info,
                 const GeometryOptions& options, Cell origin) {
  for (int32_t y = 0; y < code.size; ++y) {
    for (int32_t x = 0; x < code.size; ++x) {
      const std::size_t i = CellIndex(x, y, code.size);
      const bool hidden = !options.hidden.empty() && options.hidden[i] != 0 &&
                          info[i].role == Role::kData;
      if (code.modules[i] == 0 || hidden) {
        continue;
      }
      if (info[i].role == Role::kTiming && !options.timing_as_data) {
        Mark(c.cells, c.timing, origin.x + x, origin.y + y);
        continue;
      }
      if (AsData(info[i].role, options)) {
        Mark(c.cells, c.data, origin.x + x, origin.y + y);
      }
    }
  }
}

void MarkFinderGuard(Canvas& c, Cell origin, int32_t size) {
  const int32_t far_x = origin.x + size;
  const int32_t far_y = origin.y + size;
  const auto mark = [&c](int32_t x, int32_t y) {
    if (x >= 0 && y >= 0 && x < c.cells && y < c.cells) {
      Mark(c.cells, c.guard, x, y);
    }
  };
  for (int32_t i = -1; i <= 7; ++i) {
    mark(origin.x + i, origin.y - 1);
    mark(origin.x - 1, origin.y + i);
    mark(far_x - 1 - i, origin.y - 1);
    mark(far_x, origin.y + i);
    mark(origin.x - 1, far_y - 1 - i);
    mark(origin.x + i, far_y);
  }
}

void FillDecoration(Canvas& c, const SilhouetteSpec& spec, int32_t side,
                    int32_t span, int32_t pad, uint32_t seed, bool by_centre,
                    bool area) {
  for (int32_t y = 0; y < c.cells; ++y) {
    for (int32_t x = 0; x < c.cells; ++x) {
      const bool inner = x >= c.origin.x && y >= c.origin.y &&
                         x < c.origin.x + side && y < c.origin.y + side;
      const uint32_t h =
          Finalize(seed ^ (static_cast<uint32_t>(x) * 0x9E3779B1U) ^
                   (static_cast<uint32_t>(y) * 0x85EBCA77U));
      const auto i = CellIndex(x, y, c.cells);
      const bool chosen = (h >> 31U) != 0;
      if (inner || c.guard[i] != 0 || (!chosen && !area)) {
        continue;
      }
      const bool inside = CellInside(spec, x - pad, y - pad, span, by_centre);
      if (area && inside) {
        c.area[i] = 2;
      }
      if (chosen && inside) {
        Mark(c.cells, by_centre ? c.edge : c.decoration, x, y);
      }
    }
  }
}

PatternCanvas PatternOver(const Canvas& c, const encoder::QrCode& code,
                          const std::vector<roles::ModuleInfo>& info,
                          const GeometryOptions& o, Cell origin) {
  PatternCanvas p{
      .cells = c.cells,
      .area = c.area,
      .ink = std::vector<uint8_t>(c.area.size(), 0),
      .cx = ((2 * int64_t{origin.x}) + code.size) * kUnit / 2,
      .cy = ((2 * int64_t{origin.y}) + code.size) * kUnit / 2,
  };
  for (std::size_t i = 0; i < c.area.size(); ++i) {
    p.ink[i] = (c.decoration[i] != 0 || c.edge[i] != 0) ? 1 : 0;
  }
  for (int32_t y = 0; y < code.size; ++y) {
    for (int32_t x = 0; x < code.size; ++x) {
      const std::size_t m = CellIndex(x, y, code.size);
      const std::size_t i = CellIndex(origin.x + x, origin.y + y, c.cells);
      const bool hidden = !o.hidden.empty() && o.hidden[m] != 0;
      p.area[i] = Patterned(info[m].role, hidden, o) ? 1 : 0;
      p.ink[i] = code.modules[m] != 0 ? 1 : 0;
    }
  }
  return p;
}

}
