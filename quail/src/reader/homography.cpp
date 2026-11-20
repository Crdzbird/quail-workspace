/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/homography.h"

#include <array>
#include <cmath>
#include <cstddef>
#include <utility>

namespace quail::reader {

bool MapPoint(const Homography& t, double x, double y, double& ox, double& oy) {
  const auto& h = t.h;
  const double w = (h[6] * x) + (h[7] * y) + h[8];
  if (std::abs(w) < 1e-12) {
    return false;
  }
  ox = ((h[0] * x) + (h[1] * y) + h[2]) / w;
  oy = ((h[3] * x) + (h[4] * y) + h[5]) / w;
  return true;
}

bool SolveHomography(const std::array<double, 8>& from,
                     const std::array<double, 8>& to, Homography& out) {
  std::array<std::array<double, 9>, 8> m{};
  for (std::size_t i = 0; i < 4; ++i) {
    const double x = from.at(2 * i);
    const double y = from.at((2 * i) + 1);
    const double u = to.at(2 * i);
    const double v = to.at((2 * i) + 1);
    m.at(2 * i) = {x, y, 1, 0, 0, 0, -u * x, -u * y, u};
    m.at((2 * i) + 1) = {0, 0, 0, x, y, 1, -v * x, -v * y, v};
  }
  for (std::size_t c = 0; c < 8; ++c) {
    std::size_t pivot = c;
    for (std::size_t r = c + 1; r < 8; ++r) {
      if (std::abs(m.at(r).at(c)) > std::abs(m.at(pivot).at(c))) {
        pivot = r;
      }
    }
    if (std::abs(m.at(pivot).at(c)) < 1e-12) {
      return false;
    }
    std::swap(m.at(c), m.at(pivot));
    for (std::size_t r = 0; r < 8; ++r) {
      if (r == c) {
        continue;
      }
      const double f = m.at(r).at(c) / m.at(c).at(c);
      for (std::size_t k = c; k < 9; ++k) {
        m.at(r).at(k) -= f * m.at(c).at(k);
      }
    }
  }
  for (std::size_t i = 0; i < 8; ++i) {
    out.h.at(i) = m.at(i).at(8) / m.at(i).at(i);
  }
  out.h[8] = 1;
  return true;
}

}
