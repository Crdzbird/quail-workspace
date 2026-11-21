/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_RINGS_H_
#define QUAIL_GEOMETRY_RINGS_H_

#include <cstdint>

#include "geometry/path.h"
#include "geometry/silhouette.h"

namespace quail::geometry {

/// Where ring decoration goes (ADR 0026); lengths in units.
struct RingSpec {
  /// Centre of the symbol.
  int32_t cx = 0;
  int32_t cy = 0;
  /// Half the side of the protected square around the symbol: no dash
  /// comes closer to the centre along either axis.
  int32_t clear = 0;
  /// Dash width.
  int32_t stroke = 0;
  /// Side of the square canvas.
  int32_t canvas = 0;
  /// Left and top edge, and side, of the outline's square.
  int32_t outline_at = 0;
  int32_t outline_span = 0;
  uint32_t seed = 0;
};

/// Adds rings one module apart around the symbol, broken into seeded
/// dashes with round ends (dots when short). Dashes are cut where their
/// centre line leaves the outline or comes within the stroke's half width
/// of the protected square. Every dash winds the same way, so the layer
/// fills the same under the even-odd and the non-zero rule.
void AddRings(Path& path, const SilhouetteSpec& outline, const RingSpec& spec);

/// Cells to add on each side of the protected square so that a circle
/// around it holds `band` full rings beyond its corners: ceil(band / sqrt 2).
int32_t RingMargin(int32_t band);

}

#endif
