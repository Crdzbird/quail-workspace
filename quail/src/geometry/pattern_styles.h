/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_PATTERN_STYLES_H_
#define QUAIL_GEOMETRY_PATTERN_STYLES_H_

#include <cstdint>
#include <vector>

#include "geometry/path.h"
#include "geometry/style.h"

namespace quail::geometry {

/// Where a pattern draws (ADR 0029), one byte per canvas cell, row-major.
struct PatternCanvas {
  int32_t cells = 0;
  /// 0: nothing is drawn; 1: the symbol (data layer); 2: decoration
  /// around it (the decoration edge layer, clipped to the outline).
  std::vector<uint8_t> area;
  /// 1 where the cell is dark.
  std::vector<uint8_t> ink;
  /// Centre of the symbol, in units.
  int64_t cx = 0;
  int64_t cy = 0;
};

/// Adds the pattern of `spec` over `canvas`: the parts over area 1 to
/// `symbol` and over area 2 to `decoration`. Lines become ribbons whose
/// width is the local line spacing times `spec.light` over light modules
/// and `spec.dark` over dark ones (thousandths), eased in the last 0.15
/// module before a module edge; halftone dots become circles. Every
/// subpath is clockwise and neighbours overlap, so both layers fill with
/// the non-zero rule. Integer arithmetic only.
void AddPattern(const PatternSpec& spec, const PatternCanvas& canvas,
                Path& symbol, Path& decoration);

}

#endif
