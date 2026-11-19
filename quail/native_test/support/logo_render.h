/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_NATIVE_TEST_LOGO_RENDER_H_
#define QUAIL_NATIVE_TEST_LOGO_RENDER_H_

#include <cstdint>
#include <random>

#include "encoder/types.h"
#include "raster/rasterizer.h"
#include "solver/logo_solver.h"

namespace quail::test {

/// How harsh the simulated capture is.
struct Degradation {
  int blur_radius = 1;
  int noise = 25;
};

/// Renders `code` with the excavation of `logo` at `ppm` pixels per module
/// and a 4-module quiet zone, paints random pixels inside the logo (a
/// stand-in for real logo artwork), then blurs and adds noise.
raster::Raster RenderWithLogo(const encoder::QrCode& code,
                              const solver::LogoRequest& logo,
                              const std::vector<uint8_t>& excavated, int ppm,
                              const Degradation& degradation,
                              std::mt19937_64& rng);

}

#endif
