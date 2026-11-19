/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_RASTER_RASTERIZER_H_
#define QUAIL_RASTER_RASTERIZER_H_

#include <cstdint>
#include <vector>

#include "geometry/path.h"

namespace quail::raster {

/// An 8-bit grayscale image: 255 is light, 0 is fully dark.
struct Raster {
  int32_t width = 0;
  int32_t height = 0;
  std::vector<uint8_t> gray;
};

/// Largest supported pixels per module.
constexpr int32_t kMaxPixelsPerModule = 64;

/// Largest output, in pixels.
constexpr int64_t kMaxPixels = 67108864;

/// Renders every layer of `geometry` at `pixels_per_module` (1 to 64) with
/// 4 x 4 supersampling, the even-odd rule inside a layer and the union of all
/// layers. Integer arithmetic only, so the output is identical everywhere
/// (ADR 0007). Points must lie within [-width, 2 * width] and the same for
/// height, as ParseIr guarantees. Returns an empty raster on invalid input or
/// when the output would exceed kMaxPixels.
Raster Rasterize(const geometry::Geometry& geometry, int32_t pixels_per_module);

}

#endif
