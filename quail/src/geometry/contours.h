/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_CONTOURS_H_
#define QUAIL_GEOMETRY_CONTOURS_H_

#include <cstdint>
#include <vector>

#include "geometry/path.h"

namespace quail::geometry {

/// A corner of a traced outline, in whole modules.
struct GridPoint {
  int32_t x = 0;
  int32_t y = 0;
};

/// Traces the outlines of the 4-connected dark regions of `mask` (`width` by
/// `height`, non-zero is dark) as closed loops of corner points. Each loop
/// keeps dark cells on its right in y-down coordinates, so outer outlines run
/// clockwise and holes counter-clockwise. Diagonal neighbours stay separate.
std::vector<std::vector<GridPoint>> TraceLoops(const std::vector<uint8_t>& mask,
                                               int width, int height);

/// Adds every outline of `mask` to `path` in the order of TraceLoops, with
/// rounded corners as AddRoundedLoop.
void AddContours(Path& path, const std::vector<uint8_t>& mask, int32_t cells,
                 int32_t convex, int32_t concave);

/// Adds `loop` to `path`, scaled to units and shifted by (ox, oy). Convex
/// corners are rounded with `convex` and concave corners with `concave`
/// (both 0 to kUnit / 2).
void AddRoundedLoop(Path& path, const std::vector<GridPoint>& loop, int32_t ox,
                    int32_t oy, int32_t convex, int32_t concave,
                    uint16_t group);

}

#endif
