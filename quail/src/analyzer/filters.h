/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ANALYZER_FILTERS_H_
#define QUAIL_ANALYZER_FILTERS_H_

#include "raster/rasterizer.h"

namespace quail::analyzer {

/// Image filters that imitate what a camera and a reader do to a code.

/// Box blur over 5 x 5 pixels, one axis after the other with rounding in
/// between; pixels outside the image read light.
raster::Raster Blur(const raster::Raster& in);

/// Binarizes `in` against the local mean, as zxing-cpp's HybridBinarizer
/// does: 0 where a pixel is darker than the mean of the 5 x 5 blocks around
/// its 16 pixel block, else 255.
raster::Raster Binarize(const raster::Raster& in);

}

#endif
