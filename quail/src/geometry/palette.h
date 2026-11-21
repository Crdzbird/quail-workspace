/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_PALETTE_H_
#define QUAIL_GEOMETRY_PALETTE_H_

#include <cstdint>
#include <vector>

#include "geometry/path.h"

namespace quail::geometry {

/// Largest palette (ADR 0025).
constexpr int32_t kMaxPalette = 16;

/// Puts a palette slot, 0 to `size` - 1, in the group id of every subpath
/// of `path` (ADR 0025). The slot is a hash of `seed` and the subpath's
/// first point, so a module keeps its colour when other modules change.
void TagPalette(Path& path, int32_t size, uint32_t seed);

/// The subpaths of `path` by group id: element g holds every subpath of
/// group g, in order, and is empty when there is none.
std::vector<Path> SplitByGroup(const Path& path);

}

#endif
