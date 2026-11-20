/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_C_API_GEOMETRY_INPUT_H_
#define QUAIL_C_API_GEOMETRY_INPUT_H_

#include <cstdint>

#include "geometry/path.h"
#include "geometry/style.h"
#include "quail.h"

namespace quail::c_api {

/// Whether `v` is 0 or 1.
bool Flag(int32_t v);

/// Converts and validates C geometry options.
bool ToGeometry(const qr_geometry_options& in, geometry::GeometryOptions& out);

/// Parses and validates a path IR buffer.
bool ParseInput(const uint8_t* ir, int64_t ir_length, geometry::Geometry& out);

}

#endif
