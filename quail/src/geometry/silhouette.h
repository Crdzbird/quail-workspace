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

/// A silhouette. `param` is the corner radius of kRoundedSquare in
/// thousandths of half the side (0 to 1000) and the exponent of kSquircle
/// (4, 6 or 8). `points` holds x, y pairs of a closed kPolygon outline in
/// the unit square, 0 to kShapeOne each, 3 to kMaxOutlinePoints vertices.
struct SilhouetteSpec {
  SilhouetteKind kind = SilhouetteKind::kSquare;
  int32_t param = 0;
  std::vector<int32_t> points;
  SilhouetteFit fit = SilhouetteFit::kSymbol;
  /// Under kSeamless, keeps the cells along the outer sides of the three
  /// finder patterns light, so each eye keeps its 1:1:3:1:1 ratio.
  bool finder_guard = true;
};

/// Whether `spec` is in range.
bool ValidSilhouette(const SilhouetteSpec& spec);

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

/// Adds the outline spanning the square from (x0, y0) with side `size`
/// units.
void AddOutline(Path& path, const SilhouetteSpec& spec, int32_t x0, int32_t y0,
                int32_t size);

}

#endif
