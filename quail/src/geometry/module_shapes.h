/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_MODULE_SHAPES_H_
#define QUAIL_GEOMETRY_MODULE_SHAPES_H_

#include <cstdint>
#include <vector>

#include "geometry/path.h"
#include "geometry/style.h"

namespace quail::geometry {

/// Draws every marked cell of `mask`, a square grid of `cells` by `cells`,
/// in `style`. Full squares, connected and liquid modules are traced as
/// merged outlines, so neighbours show no seams.
void AddModules(Path& path, const std::vector<uint8_t>& mask, int32_t cells,
                const ModuleStyle& style);

}

#endif
