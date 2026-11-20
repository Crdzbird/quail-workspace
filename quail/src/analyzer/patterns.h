/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ANALYZER_PATTERNS_H_
#define QUAIL_ANALYZER_PATTERNS_H_

#include <cstdint>

#include "raster/rasterizer.h"

namespace quail::analyzer {

/// Deviation reported for a pattern that is missing or broken.
constexpr int32_t kBroken = 1000;

/// A pixel is dark when its gray value is under this.
constexpr uint8_t kDarkBelow = 128;

/// Deviations are the largest difference between a run and its share of
/// the pattern, in permille of the module size the pattern implies, as
/// zxing-cpp's `IsPattern` measures them (it rejects 750 and more).

/// Deviation of the 1:1:3:1:1 finder ratio on the line through
/// pixel (cx, cy) along (dx, dy), each -1, 0 or 1. Pixels outside the
/// image read light.
int32_t FinderDeviation(const raster::Raster& image, int32_t cx, int32_t cy,
                        int32_t dx, int32_t dy);

/// Deviation of the 1:1:1 light, dark, light ratio of an
/// alignment pattern centred on pixel (cx, cy) along (dx, dy).
int32_t AlignmentDeviation(const raster::Raster& image, int32_t cx, int32_t cy,
                           int32_t dx, int32_t dy);

/// Deviation in permille of the runs on a timing line of `length` pixels
/// from (x, y) along (dx, dy) from one module (`ppm` pixels) each; leading
/// and trailing light runs are ignored and there must be `dark_runs`
/// dark runs.
int32_t TimingDeviation(const raster::Raster& image, int32_t x, int32_t y,
                        int32_t dx, int32_t dy, int32_t length, int32_t ppm,
                        int32_t dark_runs);

}

#endif
