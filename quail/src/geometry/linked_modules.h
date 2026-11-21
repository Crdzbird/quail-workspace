/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_LINKED_MODULES_H_
#define QUAIL_GEOMETRY_LINKED_MODULES_H_

#include <cstdint>
#include <vector>

#include "geometry/path.h"
#include "geometry/style.h"

namespace quail::geometry {

/// Adds bars (ADR 0025): every run of marked cells along a row
/// (`horizontal`) or a column becomes one bar `style.scale` thick with
/// corners of `style.radius`; a lone cell is a single short bar. Bars do
/// not overlap, so the layer stays even-odd.
void AddBars(Path& path, const std::vector<uint8_t>& mask, int32_t cells,
             const ModuleStyle& style, bool horizontal);

/// Adds a chain (ADR 0025): a dot of diameter `style.scale` on every
/// marked cell and a link of the same width to each marked diagonal
/// neighbour, and with `orthogonal` to the row and column neighbours too.
/// Every subpath is clockwise and they overlap, so the layer must be
/// filled with the non-zero rule.
void AddChain(Path& path, const std::vector<uint8_t>& mask, int32_t cells,
              const ModuleStyle& style, bool orthogonal);

}

#endif
