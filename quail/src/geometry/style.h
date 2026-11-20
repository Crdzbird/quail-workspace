/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_STYLE_H_
#define QUAIL_GEOMETRY_STYLE_H_

#include <cstdint>
#include <vector>

#include "geometry/path.h"
#include "geometry/shapes.h"
#include "geometry/silhouette.h"

namespace quail::geometry {

/// Shape of data, timing and decoration modules (R3).
enum class ModuleShape : uint8_t {
  kSquare = 0,
  kRounded = 1,
  kCircle = 2,
  kDiamond = 3,
  kConnected = 4,
  kLiquid = 5,
};

/// Style of a module layer. `scale` is the shape size in units (1 to
/// kUnit) for per-module shapes. Full-size squares are traced as merged
/// outlines, so adjacent modules render without seams. `radius` is the corner
/// radius in units: for kRounded up to scale / 2, for kConnected and kLiquid up
/// to kUnit / 2 (kLiquid also fills inner corners with it).
struct ModuleStyle {
  ModuleShape shape = ModuleShape::kSquare;
  int32_t scale = kUnit;
  int32_t radius = kUnit / 4;
};

/// Shape of a finder or alignment frame or ball. kDiamond is for balls only.
/// kAsData draws the pattern's modules in the data layer with the data style.
enum class EyeShape : uint8_t {
  kSquare = 0,
  kRounded = 1,
  kCircle = 2,
  kDiamond = 3,
  kAsData = 4,
};

/// Style of a finder or alignment frame or ball. `radii` (units, top left,
/// top right, bottom right, bottom left) apply to kRounded and are given for
/// the top-left finder; with `mirror` the other finders get mirrored radii.
struct EyeStyle {
  EyeShape shape = EyeShape::kSquare;
  Radii radii = {0, 0, 0, 0};
  bool mirror = true;
};

/// Everything that shapes the geometry of a symbol.
struct GeometryOptions {
  int32_t quiet_zone = 4;
  ModuleStyle data;
  bool timing_as_data = true;
  ModuleStyle timing;
  EyeStyle finder_frame;
  EyeStyle finder_ball;
  EyeStyle alignment_frame;
  EyeStyle alignment_ball;
  /// Outer outline (ADR 0021); every shape but kSquare adds decoration
  /// modules outside the quiet zone, each lying wholly inside the outline.
  SilhouetteSpec silhouette;
  /// Empty modules between the outline and the edge, 0 to 16.
  int32_t outer_padding = 0;
  uint32_t decoration_seed = 0;
  /// Data modules to leave out (logo excavation, ADR 0015): empty, or one
  /// byte per module of the symbol, non-zero to hide. Only data modules are
  /// hidden; function patterns are always drawn.
  std::vector<uint8_t> hidden;
};

/// Whether every option is in range.
bool ValidOptions(const GeometryOptions& options);

}

#endif
