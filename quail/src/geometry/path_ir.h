/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_PATH_IR_H_
#define QUAIL_GEOMETRY_PATH_IR_H_

#include <cstdint>
#include <span>
#include <vector>

#include "geometry/path.h"

namespace quail::geometry {

constexpr uint16_t kIrFormatVersion = 1;
constexpr uint32_t kIrHeaderSize = 32;
constexpr uint32_t kIrLayerEntrySize = 32;

/// Largest accepted width or height, in units (16384 modules).
constexpr int32_t kIrMaxExtent = 16384 * kUnit;

/// Serializes `geometry` into the path IR of ADR 0006.
std::vector<uint8_t> SerializeIr(const Geometry& geometry);

/// Parses and fully validates a path IR buffer. Returns false on any
/// malformed input without reading out of bounds.
bool ParseIr(std::span<const uint8_t> bytes, Geometry& out);

}

#endif
