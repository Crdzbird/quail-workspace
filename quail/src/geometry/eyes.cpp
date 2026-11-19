/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/eyes.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>

#include "geometry/shapes.h"

namespace quail::geometry {
namespace {

Radii EffectiveRadii(const EyeStyle& style, int group) {
  if (style.shape != EyeShape::kRounded) {
    return {0, 0, 0, 0};
  }
  return style.mirror ? MirrorRadii(style.radii, group) : style.radii;
}

}

void AddFrame(Path& path, int32_t x, int32_t y, int32_t side,
              const EyeStyle& style, int group) {
  const auto g = static_cast<uint16_t>(group);
  const int32_t s = side * kUnit;
  if (style.shape == EyeShape::kCircle) {
    AddCircle(path, x + (s / 2), y + (s / 2), s / 2, g);
    AddCircle(path, x + (s / 2), y + (s / 2), (s / 2) - kUnit, g);
    return;
  }
  const Radii outer = EffectiveRadii(style, group);
  Radii inner{};
  for (std::size_t i = 0; i < inner.size(); ++i) {
    inner.at(i) = std::max(outer.at(i) - kUnit, 0);
  }
  AddRoundedRect(path, x, y, x + s, y + s, outer, g);
  AddRoundedRect(path, x + kUnit, y + kUnit, x + s - kUnit, y + s - kUnit,
                 inner, g);
}

void AddBall(Path& path, int32_t x, int32_t y, int32_t side,
             const EyeStyle& style, int group) {
  const auto g = static_cast<uint16_t>(group);
  const int32_t s = side * kUnit;
  if (style.shape == EyeShape::kCircle) {
    AddCircle(path, x + (s / 2), y + (s / 2), s / 2, g);
    return;
  }
  if (style.shape == EyeShape::kDiamond) {
    AddDiamond(path, x + (s / 2), y + (s / 2), s / 2, g);
    return;
  }
  AddRoundedRect(path, x, y, x + s, y + s, EffectiveRadii(style, group), g);
}

}
