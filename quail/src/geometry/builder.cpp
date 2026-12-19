/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/builder.h"

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <optional>
#include <utility>
#include <vector>

#include "encoder/cell_index.h"
#include "geometry/canvas.h"
#include "geometry/eyes.h"
#include "geometry/module_shapes.h"
#include "geometry/palette.h"
#include "geometry/pattern_styles.h"
#include "geometry/rings.h"
#include "geometry/silhouette.h"
#include "roles/roles.h"

namespace quail::geometry {
namespace {

using roles::Role;

/// Where everything goes on the canvas, in modules.
struct Layout {
  /// Side of the canvas, of the outline inside it, and the padding between.
  int32_t cells = 0;
  int32_t span = 0;
  int32_t pad = 0;
  /// Top-left cell and side of the symbol with its quiet zone.
  Cell zone;
  int32_t zone_side = 0;
  /// Top-left cell of the symbol.
  Cell symbol;
  /// Side of the square around the symbol that decoration leaves free.
  int32_t inner = 0;
  /// Whether there is an outline other than the square, whether decoration
  /// runs up to the symbol, whether it is made of rings, and whether the
  /// symbol may sit off centre.
  bool outlined = false;
  bool seamless = false;
  bool rings = false;
  bool widest = false;
};

/// The square the outline must contain: the symbol and one module around
/// it for kSymbol and kSeamless (where `side` is the bare symbol), else the
/// symbol with its whole quiet zone.
int32_t InnerSquare(SilhouetteFit fit, int32_t side, int32_t size) {
  if (fit == SilhouetteFit::kQuietZone) {
    return side;
  }
  return fit == SilhouetteFit::kSeamless ? size + 2 : std::min(side, size + 2);
}

/// Places a symbol of `size` modules; nothing when no outline fits it.
std::optional<Layout> Place(int32_t size, const GeometryOptions& o) {
  const SilhouetteSpec& shape = o.silhouette;
  Layout l;
  l.pad = o.outer_padding;
  l.outlined = shape.kind != SilhouetteKind::kSquare;
  l.seamless = l.outlined && shape.fit == SilhouetteFit::kSeamless;
  l.rings = l.outlined && o.decoration_pattern == DecorationPattern::kRings;
  l.widest = l.outlined && shape.placement == SilhouettePlacement::kWidest;
  const int32_t quiet = l.seamless ? 0 : o.quiet_zone;
  l.zone_side = size + (2 * quiet);
  l.inner = InnerSquare(shape.fit, l.zone_side, size);
  const int32_t fitted =
      l.rings ? l.inner + (2 * RingMargin(o.ring_band)) : l.inner;
  const Placement placed = l.widest
                               ? PlaceWidest(shape, fitted)
                               : CentredPlacement(shape, l.zone_side, fitted);
  if (placed.span < 0) {
    return std::nullopt;
  }
  const int32_t shift = l.pad - ((l.zone_side - fitted) / 2);
  l.span = placed.span;
  l.cells = l.span + (2 * l.pad);
  l.zone = {.x = placed.x + shift, .y = placed.y + shift};
  l.symbol = {.x = l.zone.x + quiet, .y = l.zone.y + quiet};
  return l;
}

/// Marks every module and decoration cell.
Canvas Draw(const encoder::QrCode& code,
            const std::vector<roles::ModuleInfo>& info,
            const GeometryOptions& options, const Layout& l) {
  Canvas c = EmptyCanvas(l.cells, l.zone);
  if (l.seamless && options.silhouette.finder_guard && !l.rings) {
    MarkFinderGuard(c, l.symbol, code.size);
  }
  MarkModules(c, code, info, options, l.symbol);
  if (l.outlined && !l.rings) {
    FillDecoration(c, options.silhouette, l.zone_side, l.span, l.pad,
                   ContentSeed(code, options.decoration_seed), l.seamless,
                   options.pattern.style != PatternStyle::kNone);
  }
  return c;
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
  AddLayer(
      g, role, std::move(path),
      Chained(options.data) || options.pattern.style != PatternStyle::kNone);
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
  const std::array<Cell, 3> finders = {
      Cell{.x = 0, .y = 0},
      Cell{.x = s - 7, .y = 0},
      Cell{.x = 0, .y = s - 7},
  };
  for (int i = 0; i < 3; ++i) {
    const Cell& finder = finders.at(static_cast<std::size_t>(i));
    const int32_t x = (origin.x + finder.x) * kUnit;
    const int32_t y = (origin.y + finder.y) * kUnit;
    if (o.finder_frame.shape != EyeShape::kAsData) {
      AddFrame(frames, x, y, 7, o.finder_frame, i);
    }
    if (o.finder_ball.shape != EyeShape::kAsData) {
      AddBall(balls, x + (2 * kUnit), y + (2 * kUnit), 3, o.finder_ball, i);
    }
  }
  for (int32_t y = 0; y < s; ++y) {
    for (int32_t x = 0; x < s; ++x) {
      const auto& m = info[CellIndex(x, y, s)];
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

/// The rings of decoration of `l` (ADR 0026).
RingSpec RingsOf(const Layout& l, const GeometryOptions& options,
                 uint32_t seed) {
  return {
      .cx = ((2 * l.zone.x) + l.zone_side) * kUnit / 2,
      .cy = ((2 * l.zone.y) + l.zone_side) * kUnit / 2,
      .clear = l.inner * kUnit / 2,
      .stroke = options.data.scale,
      .canvas = l.cells * kUnit,
      .outline_at = l.pad * kUnit,
      .outline_span = l.span * kUnit,
      .seed = seed,
  };
}

/// The paths of the data and decoration layers.
struct Body {
  Path data;
  Path decoration;
  /// Decoration that renderers clip to the outline.
  Path edge;
};

Body BodyOf(const Canvas& c, const encoder::QrCode& code,
            const std::vector<roles::ModuleInfo>& info,
            const GeometryOptions& options, const Layout& l) {
  Body body;
  if (options.pattern.style != PatternStyle::kNone) {
    AddPattern(options.pattern, PatternOver(c, code, info, options, l.symbol),
               body.data, body.edge);
  } else {
    AddModules(body.decoration, c.decoration, c.cells, options.data);
    AddModules(body.edge, c.edge, c.cells, options.data);
    AddModules(body.data, c.data, c.cells, options.data);
  }
  if (l.rings) {
    AddRings(body.edge, options.silhouette,
             RingsOf(l, options, ContentSeed(code, options.decoration_seed)));
  }
  return body;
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
  const std::size_t modules = CellCount(code.size);
  if (!ValidOptions(options) || code.size <= 0 ||
      code.modules.size() != modules ||
      (!options.hidden.empty() && options.hidden.size() != modules)) {
    return false;
  }
  const std::optional<Layout> placed = Place(code.size, options);
  if (!placed) {
    return false;
  }
  const Layout& l = *placed;
  const auto info = roles::Classify(code.version);
  const Canvas c = Draw(code, info, options, l);
  Body body = BodyOf(c, code, info, options, l);
  out = Geometry{
      .width = l.cells * kUnit,
      .height = l.cells * kUnit,
      .layers = {},
      .outline = {},
      .symbol_x = l.widest ? l.symbol.x : -1,
      .symbol_y = l.widest ? l.symbol.y : -1,
  };
  AddColoured(out, LayerRole::kDecoration, std::move(body.decoration), options);
  AddColoured(out, LayerRole::kDecorationEdge, std::move(body.edge), options);
  AddColoured(out, LayerRole::kData, std::move(body.data), options);
  Path timing;
  AddModules(timing, c.timing, c.cells, options.timing);
  AddLayer(out, LayerRole::kTiming, std::move(timing), Chained(options.timing));
  AddEyes(out, code, info, options, l.symbol);
  if (l.outlined || l.pad > 0) {
    AddOutline(out.outline, options.silhouette, l.pad * kUnit, l.pad * kUnit,
               l.span * kUnit);
  }
  return true;
}

}
