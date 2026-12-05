/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/eyes.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>

#include "geometry/shapes.h"

namespace quail::geometry {
namespace {

/// Lobed balls (ADR 0030): lobes, base and depth in thousandths.
constexpr int32_t kFlowerLobes = 8;
constexpr int32_t kFlowerBase = 930;
constexpr int32_t kFlowerDepth = 70;
constexpr int32_t kPetalLobes = 4;
constexpr int32_t kPetalBase = 900;
constexpr int32_t kPetalDepth = 100;

/// One dot of half a module radius on every module of the ring of a
/// `side` by `side` frame at (x, y).
void AddDots(Path& path, int32_t x, int32_t y, int32_t side, uint16_t g) {
  for (int32_t j = 0; j < side; ++j) {
    for (int32_t i = 0; i < side; ++i) {
      if (i != 0 && j != 0 && i != side - 1 && j != side - 1) {
        continue;
      }
      AddCircle(path, x + (i * kUnit) + (kUnit / 2),
                y + (j * kUnit) + (kUnit / 2), kUnit / 2, g);
    }
  }
}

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
  if (style.shape == EyeShape::kSquircle) {
    AddSquircle(path, x + (s / 2), y + (s / 2), s / 2, g);
    AddSquircle(path, x + (s / 2), y + (s / 2), (s / 2) - kUnit, g);
    return;
  }
  if (style.shape == EyeShape::kDotted) {
    AddDots(path, x, y, side, g);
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
  if (style.shape == EyeShape::kSquircle) {
    AddSquircle(path, x + (s / 2), y + (s / 2), s / 2, g);
    return;
  }
  if (style.shape == EyeShape::kFlower) {
    AddLobes(path, x + (s / 2), y + (s / 2), s / 2, kFlowerLobes, kFlowerBase,
             kFlowerDepth, g);
    return;
  }
  if (style.shape == EyeShape::kPetals) {
    AddLobes(path, x + (s / 2), y + (s / 2), s / 2, kPetalLobes, kPetalBase,
             kPetalDepth, g);
    return;
  }
  AddRoundedRect(path, x, y, x + s, y + s, EffectiveRadii(style, group), g);
}

}
