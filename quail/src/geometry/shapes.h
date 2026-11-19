/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_SHAPES_H_
#define QUAIL_GEOMETRY_SHAPES_H_

#include <array>
#include <cstdint>

#include "geometry/path.h"

namespace quail::geometry {

/// Corner radii in units: top left, top right, bottom right, bottom left.
using Radii = std::array<int32_t, 4>;

/// Adds a rectangle from (x0, y0) to (x1, y1) with per-corner radii, each
/// clamped to half of the shorter side.
void AddRoundedRect(Path& path, int32_t x0, int32_t y0, int32_t x1, int32_t y1,
                    const Radii& radii, uint16_t group);

/// Adds a circle centred at (cx, cy) with radius r as four cubics.
void AddCircle(Path& path, int32_t cx, int32_t cy, int32_t r, uint16_t group);

/// Adds a diamond centred at (cx, cy) reaching `half` units in each axis.
void AddDiamond(Path& path, int32_t cx, int32_t cy, int32_t half,
                uint16_t group);

/// Mirrors top-left radii for a finder in corner `group` (0 top left, 1 top
/// right, 2 bottom left) so that shapes point the same way to the centre.
Radii MirrorRadii(const Radii& radii, int group);

}

#endif
