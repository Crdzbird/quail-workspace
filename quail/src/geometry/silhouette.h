/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_SILHOUETTE_H_
#define QUAIL_GEOMETRY_SILHOUETTE_H_

#include <cstdint>
#include <vector>

#include "geometry/path.h"

namespace quail::geometry {

/// Side of the unit square in custom outline coordinates (Q16).
constexpr int32_t kShapeOne = 65536;

/// Most vertices of a custom outline.
constexpr int32_t kMaxOutlinePoints = 512;

/// Outer outline of the code (ADR 0021). Regular polygons and any other
/// outline are kPolygon with points chosen by the caller.
enum class SilhouetteKind : uint8_t {
  kSquare = 0,
  kCircle = 1,
  kRoundedSquare = 2,
  kSquircle = 3,
  kPolygon = 4,
};

/// What the outline must contain: the symbol with one module of its quiet
/// zone (it may cut through the rest of the quiet zone's corners) or the
/// symbol with its whole quiet zone. The one module keeps codes readable
/// on dark pages (measured in benchmarks/silhouettes-0021.md). kSeamless
/// (ADR 0024) contains the symbol and one module around it but lets
/// decoration run up to the symbol, so the outline reads as one shape of
/// modules; it ignores the quiet zone.
enum class SilhouetteFit : uint8_t {
  kSymbol = 0,
  kQuietZone = 1,
  kSeamless = 2,
};

/// Where the symbol sits inside the outline (ADR 0025): in the centre, or
/// in the largest square the outline holds, wherever that is, so figures
/// such as an animal or a person can carry a code.
enum class SilhouettePlacement : uint8_t { kCentre = 0, kWidest = 1 };

/// A silhouette. `param` is the corner radius of kRoundedSquare in
/// thousandths of half the side (0 to 1000) and the exponent of kSquircle
/// (4, 6 or 8). `points` holds x, y pairs of a closed kPolygon outline in
/// the unit square, 0 to kShapeOne each, 3 to kMaxOutlinePoints vertices.
struct SilhouetteSpec {
  SilhouetteKind kind = SilhouetteKind::kSquare;
  int32_t param = 0;
  std::vector<int32_t> points;
  SilhouetteFit fit = SilhouetteFit::kSymbol;
  SilhouettePlacement placement = SilhouettePlacement::kCentre;
  /// Under kSeamless, keeps the cells along the outer sides of the three
  /// finder patterns light, so each eye keeps its 1:1:3:1:1 ratio.
  bool finder_guard = true;
};

/// Whether `spec` is in range.
bool ValidSilhouette(const SilhouetteSpec& spec);

/// Whether a * b < c * d, exactly, for factors of magnitude under 2^63:
/// the products of large outlines need more than 64 bits (ADR 0028).
bool ProductLess(int64_t a, int64_t b, int64_t c, int64_t d);

/// `u` to the power `n`, both in Q16 with kShapeOne as one.
int64_t PowerQ16(int64_t u, int32_t n);

/// Whether the point (nx / den, ny / den) of the unit square lies inside
/// the outline. Exact integer arithmetic (ADR 0005).
bool ShapeContains(const SilhouetteSpec& spec, int64_t nx, int64_t ny,
                   int64_t den);

/// The smallest margin m (0 to 4 * side) for which the outline, drawn over
/// side + 2m cells, contains a centred square of `inner` cells; -1 when
/// none does. Assumes containment grows with m, as for any outline that is
/// star-shaped around its centre.
int32_t SilhouetteMargin(const SilhouetteSpec& spec, int32_t side,
                         int32_t inner);

/// An outline drawn over `span` cells holding a square of the requested
/// size whose top-left cell is (x, y); `span` is -1 when none fits.
struct Placement {
  int32_t span = -1;
  int32_t x = 0;
  int32_t y = 0;
};

/// The centred placement of ADR 0021: a square of `inner` cells centred
/// in a square of `side` cells, with the smallest margin that fits.
Placement CentredPlacement(const SilhouetteSpec& spec, int32_t side,
                           int32_t inner);

/// The widest placement (ADR 0025): finds the largest axis-aligned square
/// inside the outline on a grid of the unit square, then the smallest span
/// for which a square of `inner` cells, centred in it, lies inside the
/// outline exactly. The outline need not be star-shaped.
Placement PlaceWidest(const SilhouetteSpec& spec, int32_t inner);

/// Adds the outline spanning the square from (x0, y0) with side `size`
/// units.
void AddOutline(Path& path, const SilhouetteSpec& spec, int32_t x0, int32_t y0,
                int32_t size);

}

#endif
