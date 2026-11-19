/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/finder_detector.h"

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <vector>

#include "reader/components.h"

namespace quail::reader {
namespace {

bool RingLike(const Component& r) {
  const double w = Width(r);
  const double h = Height(r);
  const double fill = static_cast<double>(r.area) / (w * h);
  const double side = (w + h) / 2;
  const double mx = (r.min_x + r.max_x + 1) / 2.0;
  const double my = (r.min_y + r.max_y + 1) / 2.0;
  return w >= 5 && h >= 5 && w / h > 0.5 && w / h < 2 && fill > 0.15 &&
         fill < 0.8 && std::abs(r.cx - mx) < 0.12 * side &&
         std::abs(r.cy - my) < 0.12 * side;
}

}

std::vector<NestedPattern> FindNested(const std::vector<Component>& parts,
                                      double low, double high) {
  std::vector<std::size_t> order(parts.size());
  for (std::size_t i = 0; i < order.size(); ++i) {
    order[i] = i;
  }
  std::ranges::sort(order, [&](std::size_t a, std::size_t b) {
    return parts[a].cx < parts[b].cx;
  });
  std::vector<double> xs;
  xs.reserve(order.size());
  for (const std::size_t i : order) {
    xs.push_back(parts[i].cx);
  }
  std::vector<NestedPattern> out;
  for (const Component& r : parts) {
    if (!RingLike(r)) {
      continue;
    }
    const double side = (Width(r) + Height(r)) / 2.0;
    const double mx = (r.min_x + r.max_x + 1) / 2.0;
    const double my = (r.min_y + r.max_y + 1) / 2.0;
    const auto from = std::ranges::lower_bound(xs, mx - (0.15 * side));
    const auto to = std::ranges::upper_bound(xs, mx + (0.15 * side));
    for (auto it = from; it != to; ++it) {
      const Component& b =
          parts[order[static_cast<std::size_t>(it - xs.begin())]];
      const double bs = (Width(b) + Height(b)) / 2.0;
      const double ratio = bs / side;
      const double fill = static_cast<double>(b.area) / (Width(b) * Height(b));
      if (&b == &r || ratio < low || ratio > high || fill < 0.3 ||
          std::abs(b.cy - my) > 0.15 * side || b.min_x <= r.min_x ||
          b.max_x >= r.max_x || b.min_y <= r.min_y || b.max_y >= r.max_y) {
        continue;
      }
      out.push_back(
          {.x = (b.cx + r.cx) / 2, .y = (b.cy + r.cy) / 2, .side = side});
      break;
    }
  }
  return out;
}

}
