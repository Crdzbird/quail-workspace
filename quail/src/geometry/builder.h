/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_BUILDER_H_
#define QUAIL_GEOMETRY_BUILDER_H_

#include "encoder/types.h"
#include "geometry/path.h"
#include "geometry/style.h"

namespace quail::geometry {

/// Builds the layered vector geometry of `code` with `options`. Returns
/// false when the options are invalid. Deterministic (ADR 0006).
bool BuildGeometry(const encoder::QrCode& code, const GeometryOptions& options,
                   Geometry& out);

/// Margin in modules added on each side for the circle silhouette: the
/// smallest m with (side + 2m)^2 >= 2 * side^2, where side includes the
/// quiet zone.
int32_t CircleMargin(int32_t side);

}

#endif
