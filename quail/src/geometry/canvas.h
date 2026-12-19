/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_CANVAS_H_
#define QUAIL_GEOMETRY_CANVAS_H_

#include <cstdint>
#include <vector>

#include "encoder/types.h"
#include "geometry/pattern_canvas.h"
#include "geometry/style.h"
#include "roles/roles.h"

namespace quail::geometry {

/// A cell position on the canvas, in modules.
struct Cell {
  int32_t x = 0;
  int32_t y = 0;
};

/// Which cells of the drawing are dark, sorted by the layer that draws
/// them. Every grid is `cells` by `cells`, row-major, 1 where marked.
struct Canvas {
  int32_t cells = 0;
  /// Top-left cell of the symbol with its quiet zone.
  Cell origin;
  std::vector<uint8_t> data;
  std::vector<uint8_t> timing;
  std::vector<uint8_t> decoration;
  /// Decoration that renderers clip to the outline (ADR 0024).
  std::vector<uint8_t> edge;
  /// Cells decoration must leave light beside the finder patterns.
  std::vector<uint8_t> guard;
  /// Where a pattern may draw (ADR 0029): 2 for decoration cells inside
  /// the outline; filled only when a pattern is asked for.
  std::vector<uint8_t> area;
};

/// An empty canvas of `side` by `side` cells.
Canvas EmptyCanvas(int32_t side, Cell origin);

/// Whether a function pattern of `role` is drawn as plain modules in the
/// data layer.
bool AsData(roles::Role role, const GeometryOptions& options);

/// A seed for decoration that depends on the code's modules and on `seed`.
uint32_t ContentSeed(const encoder::QrCode& code, uint32_t seed);

/// Marks the drawn modules of `code` at `origin` in the data and timing
/// masks of `c`.
void MarkModules(Canvas& c, const encoder::QrCode& code,
                 const std::vector<roles::ModuleInfo>& info,
                 const GeometryOptions& options, Cell origin);

/// Marks the cells along the outer sides of the three finder patterns of a
/// symbol of `size` modules at `origin`: an L of light cells per finder.
void MarkFinderGuard(Canvas& c, Cell origin, int32_t size);

/// Fills decoration cells of a seeded half of the canvas outside the
/// protected square. Cells wholly inside the outline go to the decoration
/// mask; with `by_centre` (seamless) every cell whose centre is inside goes
/// to the edge mask instead, which renderers clip to the outline. With
/// `area` every cell that could hold decoration is marked 2 in `c.area`.
void FillDecoration(Canvas& c, const SilhouetteSpec& spec, int32_t side,
                    int32_t span, int32_t pad, uint32_t seed, bool by_centre,
                    bool area);

/// The cells and darkness a pattern draws over: the symbol at `origin`
/// (area 1) and the decoration cells of `c` (area 2).
PatternCanvas PatternOver(const Canvas& c, const encoder::QrCode& code,
                          const std::vector<roles::ModuleInfo>& info,
                          const GeometryOptions& o, Cell origin);

}

#endif
