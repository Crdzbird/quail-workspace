/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/builder.h"

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <utility>

#include "geometry/contours.h"
#include "geometry/eyes.h"
#include "geometry/linked_modules.h"
#include "geometry/palette.h"
#include "geometry/rings.h"
#include "geometry/shapes.h"
#include "geometry/silhouette.h"
#include "roles/roles.h"

namespace quail::geometry {
namespace {

using roles::Role;

/// A cell position on the canvas, in modules.
struct Cell {
  int32_t x = 0;
  int32_t y = 0;
};

struct Canvas {
  int32_t cells = 0;
  /// Top-left cell of the symbol with its quiet zone.
  Cell origin;
  std::vector<uint8_t> data;
  std::vector<uint8_t> timing;
  std::vector<uint8_t> decoration;
  std::vector<uint8_t> edge;
  std::vector<uint8_t> guard;
};

void Mark(int32_t cells, std::vector<uint8_t>& mask, int32_t x, int32_t y) {
  mask[(static_cast<std::size_t>(y) * static_cast<std::size_t>(cells)) +
       static_cast<std::size_t>(x)] = 1;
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

/// Fills decoration cells of a seeded half of the canvas outside the
/// protected square. Cells wholly inside the outline go to the decoration
/// mask; with `by_centre` (seamless) every cell whose centre is inside goes
/// to the edge mask instead, which renderers clip to the outline.
void FillDecoration(Canvas& c, const SilhouetteSpec& spec, int32_t side,
                    int32_t span, int32_t pad, uint32_t seed, bool by_centre) {
  for (int32_t y = 0; y < c.cells; ++y) {
    for (int32_t x = 0; x < c.cells; ++x) {
      const bool inner = x >= c.origin.x && y >= c.origin.y &&
                         x < c.origin.x + side && y < c.origin.y + side;
      const uint32_t h =
          Finalize(seed ^ (static_cast<uint32_t>(x) * 0x9E3779B1U) ^
                   (static_cast<uint32_t>(y) * 0x85EBCA77U));
      const int64_t sx = x - pad;
      const int64_t sy = y - pad;
      const auto i =
          (static_cast<std::size_t>(y) * static_cast<std::size_t>(c.cells)) +
          static_cast<std::size_t>(x);
      if (inner || c.guard[i] != 0 || (h >> 31U) == 0) {
        continue;
      }
      if (by_centre) {
        c.edge[i] =
            ShapeContains(spec, (2 * sx) + 1, (2 * sy) + 1, int64_t{2} * span)
                ? 1
                : 0;
        continue;
      }
      const bool whole = ShapeContains(spec, sx, sy, span) &&
                         ShapeContains(spec, sx + 1, sy, span) &&
                         ShapeContains(spec, sx, sy + 1, span) &&
                         ShapeContains(spec, sx + 1, sy + 1, span);
      if (whole) {
        Mark(c.cells, c.decoration, x, y);
      }
    }
  }
}

/// Marks the cells along the outer sides of the three finder patterns of a
/// symbol of `size` modules at `origin`: an L of light cells per finder.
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

/// The square the outline must contain: the symbol and one module around
/// it for kSymbol and kSeamless (where `side` is the bare symbol), else the
/// symbol with its whole quiet zone.
int32_t InnerSquare(SilhouetteFit fit, int32_t side, int32_t size) {
  if (fit == SilhouetteFit::kQuietZone) {
    return side;
  }
  return fit == SilhouetteFit::kSeamless ? size + 2 : std::min(side, size + 2);
}

/// Marks the drawn modules of `code` at `origin` in the data and timing
/// masks of `c`.
void MarkModules(Canvas& c, const encoder::QrCode& code,
                 const std::vector<roles::ModuleInfo>& info,
                 const GeometryOptions& options, Cell origin) {
  for (int32_t y = 0; y < code.size; ++y) {
    for (int32_t x = 0; x < code.size; ++x) {
      const std::size_t i =
          (static_cast<std::size_t>(y) * static_cast<std::size_t>(code.size)) +
          static_cast<std::size_t>(x);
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

uint32_t ContentSeed(const encoder::QrCode& code, uint32_t seed) {
  uint32_t h = Mix(2166136261U, seed);
  for (const uint8_t m : code.modules) {
    h = Mix(h, m);
  }
  return h;
}

void AddModules(Path& path, const std::vector<uint8_t>& mask, int32_t cells,
                const ModuleStyle& style) {
  const bool full_square =
      style.shape == ModuleShape::kSquare && style.scale == kUnit;
  if (full_square) {
    for (const auto& loop : TraceLoops(mask, cells, cells)) {
      AddRoundedLoop(path, loop, 0, 0, 0, 0, 0);
    }
    return;
  }
  if (style.shape == ModuleShape::kBarsHorizontal ||
      style.shape == ModuleShape::kBarsVertical) {
    AddBars(path, mask, cells, style,
            style.shape == ModuleShape::kBarsHorizontal);
    return;
  }
  if (style.shape == ModuleShape::kChain ||
      style.shape == ModuleShape::kChainFull) {
    AddChain(path, mask, cells, style, style.shape == ModuleShape::kChainFull);
    return;
  }
  if (style.shape == ModuleShape::kConnected ||
      style.shape == ModuleShape::kLiquid) {
    const int32_t concave =
        style.shape == ModuleShape::kLiquid ? style.radius : 0;
    for (const auto& loop : TraceLoops(mask, cells, cells)) {
      AddRoundedLoop(path, loop, 0, 0, style.radius, concave, 0);
    }
    return;
  }
  const int32_t inset = (kUnit - style.scale) / 2;
  const int32_t half = style.scale / 2;
  for (int32_t y = 0; y < cells; ++y) {
    for (int32_t x = 0; x < cells; ++x) {
      if (mask[(static_cast<std::size_t>(y) * static_cast<std::size_t>(cells)) +
               static_cast<std::size_t>(x)] == 0) {
        continue;
      }
      const int32_t x0 = (x * kUnit) + inset;
      const int32_t y0 = (y * kUnit) + inset;
      switch (style.shape) {
        case ModuleShape::kCircle:
          AddCircle(path, x0 + half, y0 + half, half, 0);
          break;
        case ModuleShape::kDiamond:
          AddDiamond(path, x0 + half, y0 + half, half, 0);
          break;
        case ModuleShape::kRounded: {
          const int32_t r = style.radius;
          AddRoundedRect(path, x0, y0, x0 + style.scale, y0 + style.scale,
                         {r, r, r, r}, 0);
          break;
        }
        default:
          AddRoundedRect(path, x0, y0, x0 + style.scale, y0 + style.scale,
                         {0, 0, 0, 0}, 0);
          break;
      }
    }
  }
}

bool Chained(const ModuleStyle& style) {
  return style.shape == ModuleShape::kChain ||
         style.shape == ModuleShape::kChainFull;
}

void AddLayer(Geometry& g, LayerRole role, Path&& path, bool nonzero = false) {
  if (!path.empty()) {
    g.layers.push_back(
        {.role = role, .path = std::move(path), .nonzero = nonzero});
  }
}

/// Adds a data or decoration layer, its subpaths tagged with palette
/// slots when the options ask for a palette (ADR 0025).
void AddColoured(Geometry& g, LayerRole role, Path&& path,
                 const GeometryOptions& options) {
  const bool palette = options.palette_size > 0;
  if (palette) {
    TagPalette(path, options.palette_size, options.palette_seed);
  }
  AddLayer(g, role, std::move(path), Chained(options.data));
  if (palette && !g.layers.empty() && g.layers.back().role == role) {
    g.layers.back().palette = true;
  }
}

void AddEyes(Geometry& g, const encoder::QrCode& code,
             const std::vector<roles::ModuleInfo>& info,
             const GeometryOptions& o, Cell origin) {
  Path frames;
  Path balls;
  Path align_frames;
  Path align_balls;
  const int32_t s = code.size;
  const std::array<std::array<int32_t, 2>, 3> finders = {
      {{0, 0}, {s - 7, 0}, {0, s - 7}},
  };
  for (int i = 0; i < 3; ++i) {
    const int32_t x =
        (origin.x + finders.at(static_cast<std::size_t>(i))[0]) * kUnit;
    const int32_t y =
        (origin.y + finders.at(static_cast<std::size_t>(i))[1]) * kUnit;
    if (o.finder_frame.shape != EyeShape::kAsData) {
      AddFrame(frames, x, y, 7, o.finder_frame, i);
    }
    if (o.finder_ball.shape != EyeShape::kAsData) {
      AddBall(balls, x + (2 * kUnit), y + (2 * kUnit), 3, o.finder_ball, i);
    }
  }
  for (int32_t y = 0; y < s; ++y) {
    for (int32_t x = 0; x < s; ++x) {
      const auto& m =
          info[(static_cast<std::size_t>(y) * static_cast<std::size_t>(s)) +
               static_cast<std::size_t>(x)];
      if (m.role != Role::kAlignmentBall) {
        continue;
      }
      const int32_t ux = (origin.x + x) * kUnit;
      const int32_t uy = (origin.y + y) * kUnit;
      if (o.alignment_frame.shape != EyeShape::kAsData) {
        AddFrame(align_frames, ux - (2 * kUnit), uy - (2 * kUnit), 5,
                 o.alignment_frame, 0);
      }
      if (o.alignment_ball.shape != EyeShape::kAsData) {
        AddBall(align_balls, ux, uy, 1, o.alignment_ball, 0);
      }
    }
  }
  AddLayer(g, LayerRole::kAlignmentFrame, std::move(align_frames));
  AddLayer(g, LayerRole::kAlignmentBall, std::move(align_balls));
  AddLayer(g, LayerRole::kFinderFrame, std::move(frames));
  AddLayer(g, LayerRole::kFinderBall, std::move(balls));
}

}

int32_t CircleMargin(int32_t side) {
  int32_t m = 0;
  while (static_cast<int64_t>(side + (2 * m)) * (side + (2 * m)) <
         2 * static_cast<int64_t>(side) * side) {
    ++m;
  }
  return m;
}

bool BuildGeometry(const encoder::QrCode& code, const GeometryOptions& options,
                   Geometry& out) {
  const auto modules =
      static_cast<std::size_t>(code.size) * static_cast<std::size_t>(code.size);
  if (!ValidOptions(options) || code.size <= 0 ||
      code.modules.size() != modules ||
      (!options.hidden.empty() && options.hidden.size() != modules)) {
    return false;
  }
  const SilhouetteSpec& shape = options.silhouette;
  const bool seamless = shape.fit == SilhouetteFit::kSeamless &&
                        shape.kind != SilhouetteKind::kSquare;
  const int32_t quiet = seamless ? 0 : options.quiet_zone;
  const int32_t side = code.size + (2 * quiet);
  const int32_t inner = InnerSquare(shape.fit, side, code.size);
  const bool rings = options.decoration_pattern == DecorationPattern::kRings &&
                     shape.kind != SilhouetteKind::kSquare;
  const int32_t fitted =
      rings ? inner + (2 * RingMargin(options.ring_band)) : inner;
  const bool widest = shape.placement == SilhouettePlacement::kWidest &&
                      shape.kind != SilhouetteKind::kSquare;
  const Placement placed = widest ? PlaceWidest(shape, fitted)
                                  : CentredPlacement(shape, side, fitted);
  if (placed.span < 0) {
    return false;
  }
  const int32_t pad = options.outer_padding;
  const int32_t span = placed.span;
  Canvas c;
  c.cells = span + (2 * pad);
  c.origin = {
      .x = pad + placed.x - ((side - fitted) / 2),
      .y = pad + placed.y - ((side - fitted) / 2),
  };
  const auto area =
      static_cast<std::size_t>(c.cells) * static_cast<std::size_t>(c.cells);
  c.data.assign(area, 0);
  c.timing.assign(area, 0);
  c.decoration.assign(area, 0);
  c.edge.assign(area, 0);
  c.guard.assign(area, 0);
  const std::vector<roles::ModuleInfo> info = roles::Classify(code.version);
  const Cell origin{.x = c.origin.x + quiet, .y = c.origin.y + quiet};
  if (seamless && shape.finder_guard && !rings) {
    MarkFinderGuard(c, origin, code.size);
  }
  MarkModules(c, code, info, options, origin);
  if (shape.kind != SilhouetteKind::kSquare && !rings) {
    FillDecoration(c, shape, side, span, pad,
                   ContentSeed(code, options.decoration_seed), seamless);
  }
  out = Geometry{
      .width = c.cells * kUnit,
      .height = c.cells * kUnit,
      .layers = {},
      .outline = {},
      .symbol_x = widest ? origin.x : -1,
      .symbol_y = widest ? origin.y : -1,
  };
  Path decoration;
  AddModules(decoration, c.decoration, c.cells, options.data);
  AddColoured(out, LayerRole::kDecoration, std::move(decoration), options);
  Path edge;
  AddModules(edge, c.edge, c.cells, options.data);
  if (rings) {
    AddRings(edge, shape,
             {
                 .cx = ((2 * c.origin.x) + side) * kUnit / 2,
                 .cy = ((2 * c.origin.y) + side) * kUnit / 2,
                 .clear = inner * kUnit / 2,
                 .stroke = options.data.scale,
                 .canvas = c.cells * kUnit,
                 .outline_at = pad * kUnit,
                 .outline_span = span * kUnit,
                 .seed = ContentSeed(code, options.decoration_seed),
             });
  }
  AddColoured(out, LayerRole::kDecorationEdge, std::move(edge), options);
  Path data;
  AddModules(data, c.data, c.cells, options.data);
  AddColoured(out, LayerRole::kData, std::move(data), options);
  Path timing;
  AddModules(timing, c.timing, c.cells, options.timing);
  AddLayer(out, LayerRole::kTiming, std::move(timing), Chained(options.timing));
  AddEyes(out, code, info, options, origin);
  if (shape.kind != SilhouetteKind::kSquare || pad > 0) {
    AddOutline(out.outline, shape, pad * kUnit, pad * kUnit, span * kUnit);
  }
  return true;
}

}
