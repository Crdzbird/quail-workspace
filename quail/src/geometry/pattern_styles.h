/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_PATTERN_STYLES_H_
#define QUAIL_GEOMETRY_PATTERN_STYLES_H_

#include "geometry/path.h"
#include "geometry/pattern_canvas.h"
#include "geometry/style.h"

namespace quail::geometry {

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
