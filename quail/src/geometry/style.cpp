/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/style.h"

#include <algorithm>

#include "geometry/palette.h"

namespace quail::geometry {
namespace {

bool ValidModule(const ModuleStyle& style) {
  const bool per_module = style.shape == ModuleShape::kSquare ||
                          style.shape == ModuleShape::kRounded ||
                          style.shape == ModuleShape::kCircle ||
                          style.shape == ModuleShape::kDiamond;
  const bool merged = style.shape == ModuleShape::kConnected ||
                      style.shape == ModuleShape::kLiquid ||
                      style.shape == ModuleShape::kBarsHorizontal ||
                      style.shape == ModuleShape::kBarsVertical ||
                      style.shape == ModuleShape::kChain ||
                      style.shape == ModuleShape::kChainFull;
  return (per_module || merged) && style.scale >= 1 && style.scale <= kUnit &&
         style.radius >= 0 && style.radius <= kUnit / 2;
}

bool ValidEye(const EyeStyle& style, bool frame) {
  if (static_cast<int>(style.shape) > static_cast<int>(EyeShape::kAsData)) {
    return false;
  }
  if (frame && style.shape == EyeShape::kDiamond) {
    return false;
  }
  return std::ranges::all_of(
      style.radii, [](int32_t r) { return r >= 0 && r <= (7 * kUnit) / 2; });
}

}

bool ValidOptions(const GeometryOptions& options) {
  return options.quiet_zone >= 0 && options.quiet_zone <= 64 &&
         ValidModule(options.data) && ValidModule(options.timing) &&
         ValidEye(options.finder_frame, true) &&
         ValidEye(options.finder_ball, false) &&
         ValidEye(options.alignment_frame, true) &&
         ValidEye(options.alignment_ball, false) &&
         ValidSilhouette(options.silhouette) && options.outer_padding >= 0 &&
         options.outer_padding <= 16 &&
         static_cast<int>(options.decoration_pattern) <= 1 &&
         options.ring_band >= 0 && options.ring_band <= 32 &&
         options.palette_size >= 0 && options.palette_size <= kMaxPalette;
}

}
