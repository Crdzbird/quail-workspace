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
  /// Runs along each row become one bar (ADR 0025).
  kBarsHorizontal = 6,
  /// Runs along each column become one bar.
  kBarsVertical = 7,
  /// Dots linked to their diagonal neighbours.
  kChain = 8,
  /// Dots linked to their diagonal, row and column neighbours.
  kChainFull = 9,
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

/// A line or dot pattern drawn over the modules (ADR 0029).
enum class PatternStyle : uint8_t {
  kNone = 0,
  /// One Archimedean spiral from the centre of the symbol.
  kSpiral = 1,
  /// Circles around the centre.
  kConcentric = 2,
  /// Horizontal lines bent by a sine wave.
  kWaveLines = 3,
  /// Circles bent by two sine terms, like a guilloche rosette.
  kRosette = 4,
  /// Circles with eight petals.
  kMandala = 5,
  /// Vertical lines warped in both directions.
  kOpArt = 6,
  /// Dots on a 45 degree grid.
  kHalftone = 7,
};

/// A pattern over the modules (ADR 0029): each line of the style is a
/// ribbon whose width follows the module under it.
struct PatternSpec {
  PatternStyle style = PatternStyle::kNone;
  /// Distance between lines (or dots), in units, 256 to 1024.
  int32_t pitch = kUnit / 4;
  /// Ribbon width over light and dark modules, in thousandths of the
  /// local line spacing, 0 to 1200; 1000 or more closes the gaps.
  int32_t light = 120;
  int32_t dark = 1050;
  /// Whether the pattern also runs over finder and alignment patterns,
  /// which keep their eye shapes on top.
  bool patterned_finders = false;
};

/// What fills an outline around the symbol (ADR 0026).
enum class DecorationPattern : uint8_t {
  /// Seeded modules in the data's style (ADR 0021, 0024).
  kModules = 0,
  /// Seeded dashes along rings one module apart around the symbol.
  kRings = 1,
};

/// Shape of a finder or alignment frame or ball. kDiamond is for balls only.
/// kAsData draws the pattern's modules in the data layer with the data style.
enum class EyeShape : uint8_t {
  kSquare = 0,
  kRounded = 1,
  kCircle = 2,
  kDiamond = 3,
  kAsData = 4,
  /// |x|^6 + |y|^6 inside the square (ADR 0030); frames and balls.
  kSquircle = 5,
  /// Eight shallow lobes, radius 0.86 to 1 of the half side; balls only.
  kFlower = 6,
  /// Four lobes, radius 0.8 to 1 of the half side; balls only.
  kPetals = 7,
  /// One round dot of half a module radius per ring module; frames only.
  kDotted = 8,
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
  /// What fills the outline around the symbol (ADR 0026).
  DecorationPattern decoration_pattern = DecorationPattern::kModules;
  /// Under kRings, full rings beyond the protected square, 0 to 32.
  int32_t ring_band = 0;
  /// Palette slots for data and decoration subpaths, 0 (off) to 16
  /// (ADR 0025).
  int32_t palette_size = 0;
  /// Seed mixed into the choice of each subpath's slot.
  uint32_t palette_seed = 0;
  /// A line or dot pattern over the modules (ADR 0029).
  PatternSpec pattern;
  /// Data modules to leave out (logo excavation, ADR 0015): empty, or one
  /// byte per module of the symbol, non-zero to hide. Only data modules are
  /// hidden; function patterns are always drawn.
  std::vector<uint8_t> hidden;
};

/// Whether every option is in range.
bool ValidOptions(const GeometryOptions& options);

}

#endif
