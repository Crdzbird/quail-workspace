/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/linked_modules.h"

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <vector>

#include "geometry/shapes.h"

namespace quail::geometry {
namespace {

/// 1 / sqrt(2) in Q16, rounded: scales the normal of a diagonal link.
constexpr int64_t kInvSqrt2Q16 = 46341;

bool Marked(const std::vector<uint8_t>& mask, int32_t cells, int32_t x,
            int32_t y) {
  return x >= 0 && y >= 0 && x < cells && y < cells &&
         mask[(static_cast<std::size_t>(y) * static_cast<std::size_t>(cells)) +
              static_cast<std::size_t>(x)] != 0;
}

/// A clockwise rectangle of half-width `half` from the centre of cell
/// (x, y) to the centre of cell (x + dx, y + dy).
void AddLink(Path& path, int32_t x, int32_t y, int32_t dx, int32_t dy,
             int32_t half) {
  const int32_t ax = (x * kUnit) + (kUnit / 2);
  const int32_t ay = (y * kUnit) + (kUnit / 2);
  const int32_t bx = ax + (dx * kUnit);
  const int32_t by = ay + (dy * kUnit);
  const bool diagonal = dx != 0 && dy != 0;
  const auto w = static_cast<int32_t>(
      diagonal ? ((int64_t{half} * kInvSqrt2Q16) + 32768) / 65536 : half);
  const int32_t nx = -dy * w;
  const int32_t ny = dx * w;
  path.MoveTo(ax - nx, ay - ny, 0);
  path.LineTo(bx - nx, by - ny);
  path.LineTo(bx + nx, by + ny);
  path.LineTo(ax + nx, ay + ny);
  path.Close();
}

}

void AddBars(Path& path, const std::vector<uint8_t>& mask, int32_t cells,
             const ModuleStyle& style, bool horizontal) {
  const int32_t inset = (kUnit - style.scale) / 2;
  const int32_t r = std::min(style.radius, style.scale / 2);
  for (int32_t line = 0; line < cells; ++line) {
    int32_t at = 0;
    while (at < cells) {
      const auto on = [&](int32_t i) {
        return horizontal ? Marked(mask, cells, i, line)
                          : Marked(mask, cells, line, i);
      };
      if (!on(at)) {
        ++at;
        continue;
      }
      int32_t end = at;
      while (end + 1 < cells && on(end + 1)) {
        ++end;
      }
      const int32_t a = (at * kUnit) + inset;
      const int32_t b = ((end + 1) * kUnit) - inset;
      const int32_t c = (line * kUnit) + inset;
      const int32_t d = c + style.scale;
      if (horizontal) {
        AddRoundedRect(path, a, c, b, d, {r, r, r, r}, 0);
      } else {
        AddRoundedRect(path, c, a, d, b, {r, r, r, r}, 0);
      }
      at = end + 1;
    }
  }
}

void AddChain(Path& path, const std::vector<uint8_t>& mask, int32_t cells,
              const ModuleStyle& style, bool orthogonal) {
  const int32_t half = style.scale / 2;
  constexpr std::array<std::array<int32_t, 2>, 4> kLinks = {
      {
          {1, 1},
          {-1, 1},
          {1, 0},
          {0, 1},
      },
  };
  for (int32_t y = 0; y < cells; ++y) {
    for (int32_t x = 0; x < cells; ++x) {
      if (!Marked(mask, cells, x, y)) {
        continue;
      }
      AddCircle(path, (x * kUnit) + (kUnit / 2), (y * kUnit) + (kUnit / 2),
                half, 0);
      for (std::size_t i = 0; i < (orthogonal ? 4U : 2U); ++i) {
        const auto& d = kLinks.at(i);
        if (Marked(mask, cells, x + d[0], y + d[1])) {
          AddLink(path, x, y, d[0], d[1], half);
        }
      }
    }
  }
}

}
