/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/components.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <numeric>
#include <vector>

namespace quail::reader {
namespace {

std::size_t Find(std::vector<std::size_t>& parent, std::size_t i) {
  while (parent[i] != i) {
    parent[i] = parent[parent[i]];
    i = parent[i];
  }
  return i;
}

std::vector<std::size_t> JoinDark(const std::vector<uint8_t>& binary, int width,
                                  int height) {
  std::vector<std::size_t> parent(binary.size());
  std::iota(parent.begin(), parent.end(), 0);
  const auto w = static_cast<std::size_t>(width);
  for (int y = 0; y < height; ++y) {
    for (int x = 0; x < width; ++x) {
      const std::size_t i =
          (static_cast<std::size_t>(y) * w) + static_cast<std::size_t>(x);
      if (binary[i] == 0) {
        continue;
      }
      const auto join = [&](int dx, int dy) {
        const int nx = x + dx;
        const int ny = y + dy;
        if (nx < 0 || ny < 0 || nx >= width) {
          return;
        }
        const std::size_t j =
            (static_cast<std::size_t>(ny) * w) + static_cast<std::size_t>(nx);
        if (binary[j] != 0) {
          parent[Find(parent, i)] = Find(parent, j);
        }
      };
      join(-1, 0);
      join(-1, -1);
      join(0, -1);
      join(1, -1);
    }
  }
  return parent;
}

std::vector<Component> Collect(const std::vector<uint8_t>& binary, int width,
                               int height, std::vector<std::size_t>& parent) {
  const auto w = static_cast<std::size_t>(width);
  std::vector<int64_t> slot(binary.size(), -1);
  std::vector<Component> out;
  for (int y = 0; y < height; ++y) {
    for (int x = 0; x < width; ++x) {
      const std::size_t i =
          (static_cast<std::size_t>(y) * w) + static_cast<std::size_t>(x);
      if (binary[i] == 0) {
        continue;
      }
      const std::size_t root = Find(parent, i);
      if (slot[root] < 0) {
        slot[root] = static_cast<int64_t>(out.size());
        out.push_back({.min_x = x, .min_y = y, .max_x = x, .max_y = y});
      }
      Component& c = out[static_cast<std::size_t>(slot[root])];
      c.min_x = std::min(c.min_x, x);
      c.max_x = std::max(c.max_x, x);
      c.min_y = std::min(c.min_y, y);
      c.max_y = std::max(c.max_y, y);
      c.area += 1;
      c.cx += x + 0.5;
      c.cy += y + 0.5;
    }
  }
  return out;
}

}

std::vector<Component> LabelDark(const std::vector<uint8_t>& binary, int width,
                                 int height, std::size_t limit) {
  std::vector<std::size_t> parent = JoinDark(binary, width, height);
  std::vector<Component> out = Collect(binary, width, height, parent);
  for (Component& c : out) {
    c.cx /= static_cast<double>(c.area);
    c.cy /= static_cast<double>(c.area);
  }
  if (out.size() > limit) {
    std::nth_element(
        out.begin(), out.begin() + static_cast<long>(limit), out.end(),
        [](const Component& a, const Component& b) { return a.area > b.area; });
    out.resize(limit);
  }
  return out;
}

}
