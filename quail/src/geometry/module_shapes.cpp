/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/module_shapes.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <vector>

#include "encoder/cell_index.h"
#include "geometry/contours.h"
#include "geometry/linked_modules.h"
#include "geometry/shapes.h"

namespace quail::geometry {

void AddModules(Path& path, const std::vector<uint8_t>& mask, int32_t cells,
                const ModuleStyle& style) {
  const bool full_square =
      style.shape == ModuleShape::kSquare && style.scale == kUnit;
  if (full_square) {
    AddContours(path, mask, cells, 0, 0);
    return;
  }
  if (style.shape == ModuleShape::kBarsHorizontal ||
      style.shape == ModuleShape::kBarsVertical) {
    AddBars(path, mask, cells, style,
            style.shape == ModuleShape::kBarsHorizontal);
    return;
  }
  if (style.shape == ModuleShape::kChain ||
      style.shape == ModuleShape::kChainFull) {
    AddChain(path, mask, cells, style, style.shape == ModuleShape::kChainFull);
    return;
  }
  if (style.shape == ModuleShape::kConnected ||
      style.shape == ModuleShape::kLiquid) {
    const int32_t concave =
        style.shape == ModuleShape::kLiquid ? style.radius : 0;
    AddContours(path, mask, cells, style.radius, concave);
    return;
  }
  const bool curved = style.shape == ModuleShape::kCircle ||
                      style.shape == ModuleShape::kRounded;
  path.Reserve(static_cast<std::size_t>(std::ranges::count(mask, 1)),
               curved ? 10 : 5, curved ? 17 : 4);
  const int32_t inset = (kUnit - style.scale) / 2;
  const int32_t half = style.scale / 2;
  for (int32_t y = 0; y < cells; ++y) {
    for (int32_t x = 0; x < cells; ++x) {
      if (mask[CellIndex(x, y, cells)] == 0) {
        continue;
      }
      const int32_t x0 = (x * kUnit) + inset;
      const int32_t y0 = (y * kUnit) + inset;
      switch (style.shape) {
        case ModuleShape::kCircle:
          AddCircle(path, x0 + half, y0 + half, half, 0);
          break;
        case ModuleShape::kDiamond:
          AddDiamond(path, x0 + half, y0 + half, half, 0);
          break;
        case ModuleShape::kRounded: {
          const int32_t r = style.radius;
          AddRoundedRect(path, x0, y0, x0 + style.scale, y0 + style.scale,
                         {r, r, r, r}, 0);
          break;
        }
        default:
          AddRoundedRect(path, x0, y0, x0 + style.scale, y0 + style.scale,
                         {0, 0, 0, 0}, 0);
          break;
      }
    }
  }
}

}
