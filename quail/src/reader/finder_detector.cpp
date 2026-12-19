/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/finder_detector.h"

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <utility>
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

double Side(const Component& c) { return (Width(c) + Height(c)) / 2.0; }

double Fill(const Component& c) {
  return static_cast<double>(c.area) / (Width(c) * Height(c));
}

/// The indexes of the parts whose fill and size allow them to be the ball of
/// one of `rings`, with the x of their centroid, sorted by it.
std::vector<std::pair<double, std::size_t>> Balls(
    const std::vector<Component>& parts, const std::vector<std::size_t>& rings,
    double low, double high) {
  double smallest = Side(parts[rings.front()]);
  double largest = smallest;
  for (const std::size_t i : rings) {
    smallest = std::min(smallest, Side(parts[i]));
    largest = std::max(largest, Side(parts[i]));
  }
  std::vector<std::pair<double, std::size_t>> balls;
  for (std::size_t i = 0; i < parts.size(); ++i) {
    const double side = Side(parts[i]);
    if (side / smallest >= low && side / largest <= high &&
        Fill(parts[i]) >= 0.3) {
      balls.emplace_back(parts[i].cx, i);
    }
  }
  std::ranges::sort(balls);
  return balls;
}

}

std::vector<NestedPattern> FindNested(const std::vector<Component>& parts,
                                      double low, double high) {
  std::vector<std::size_t> rings;
  for (std::size_t i = 0; i < parts.size(); ++i) {
    if (RingLike(parts[i])) {
      rings.push_back(i);
    }
  }
  std::vector<NestedPattern> out;
  if (rings.empty()) {
    return out;
  }
  const auto balls = Balls(parts, rings, low, high);
  for (const std::size_t ring : rings) {
    const Component& r = parts[ring];
    const double side = Side(r);
    const double mx = (r.min_x + r.max_x + 1) / 2.0;
    const double my = (r.min_y + r.max_y + 1) / 2.0;
    const auto from =
        std::ranges::lower_bound(balls, mx - (0.15 * side), {},
                                 [](const auto& ball) { return ball.first; });
    for (auto it = from; it != balls.end() && it->first <= mx + (0.15 * side);
         ++it) {
      const Component& b = parts[it->second];
      const double ratio = Side(b) / side;
      if (&b == &r || ratio < low || ratio > high ||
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
