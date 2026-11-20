/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_NATIVE_TEST_DEGRADE_H_
#define QUAIL_NATIVE_TEST_DEGRADE_H_

#include <array>
#include <cstdint>
#include <random>

#include "raster/rasterizer.h"
#include "read_support.h"

namespace quail::test {

/// A gray image from a raster.
Gray FromRaster(const raster::Raster& r);

/// `image` centred on a `light` canvas with `margin` pixels on each side.
Gray WithMargin(const Gray& image, int margin, uint8_t light = 255);

/// Box blur of radius `radius` (0 does nothing).
void BoxBlur(Gray& image, int radius);

/// Adds uniform noise in [-amplitude, amplitude].
void AddNoise(Gray& image, int amplitude, std::mt19937_64& rng);

/// Maps 0 to `dark` and 255 to `light` linearly.
void Remap(Gray& image, int dark, int light);

/// Washes out a soft round spot of `radius` at (`cx`, `cy`) to white, like
/// a specular reflection.
void Glare(Gray& image, int cx, int cy, int radius);

/// Inverts every pixel.
void Invert(Gray& image);

/// Mirrors left to right.
void Mirror(Gray& image);

/// Fills a `size` by `size` square at (`x`, `y`) with random gray levels.
void Damage(Gray& image, int x, int y, int size, std::mt19937_64& rng);

/// Warps `src` into a `width` by `height` image: each destination pixel
/// (x, y) samples `src` at H * (x, y, 1) with bilinear filtering, `fill`
/// outside.
Gray Warp(const Gray& src, const std::array<double, 9>& h, int width,
          int height, uint8_t fill = 255);

/// The homography mapping the four `from` points onto the four `to` points
/// (x0, y0, x1, y1, ...), solved by Gaussian elimination.
std::array<double, 9> HomographyFromQuads(const std::array<double, 8>& from,
                                          const std::array<double, 8>& to);

/// The homography that maps destination pixels to source pixels for a
/// rotation of `degrees` about the centre of a `width` by `height` image.
std::array<double, 9> RotationAbout(double degrees, int width, int height);

}

#endif
