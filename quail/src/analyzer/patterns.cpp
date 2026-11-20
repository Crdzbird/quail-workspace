/* SPDX-License-Identifier: Apache-2.0 */
#include "analyzer/patterns.h"

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <vector>

namespace quail::analyzer {
namespace {

constexpr int32_t kMaxRun = 4096;

int Pixel(const raster::Raster& r, int64_t x, int64_t y) {
  if (x < 0 || y < 0 || x >= r.width || y >= r.height) {
    return 0;
  }
  const auto i = static_cast<std::size_t>((y * r.width) + x);
  return r.gray[i] < kDarkBelow ? 1 : 0;
}

/// Collects `out.size()` runs walking from (cx, cy) along (dx, dy), the
/// first starting with the dark centre pixel. Pixels outside the image read
/// light, as the page around a code; the quiet zone check judges the page.
bool Runs(const raster::Raster& r, int32_t cx, int32_t cy, int32_t dx,
          int32_t dy, std::span<int32_t> out) {
  int state = Pixel(r, cx, cy);
  if (state != 1) {
    return false;
  }
  int64_t x = cx;
  int64_t y = cy;
  for (int32_t& run : out) {
    int32_t n = 0;
    while (Pixel(r, x, y) == state) {
      ++n;
      x += dx;
      y += dy;
      if (n > kMaxRun) {
        return false;
      }
    }
    run = n;
    state = 1 - state;
  }
  return true;
}

int32_t Deviation(std::span<const int32_t> runs,
                  std::span<const int32_t> ratios) {
  int64_t total = 0;
  int64_t parts = 0;
  for (std::size_t i = 0; i < runs.size(); ++i) {
    total += runs[i];
    parts += ratios[i];
  }
  if (total == 0) {
    return kBroken;
  }
  int64_t worst = 0;
  for (std::size_t i = 0; i < runs.size(); ++i) {
    const int64_t error = (runs[i] * parts) - (ratios[i] * total);
    worst = std::max(worst, ((error < 0 ? -error : error) * 1000) / total);
  }
  return static_cast<int32_t>(std::min<int64_t>(worst, kBroken));
}

}

int32_t FinderDeviation(const raster::Raster& image, int32_t cx, int32_t cy,
                        int32_t dx, int32_t dy) {
  std::array<int32_t, 3> forward{};
  std::array<int32_t, 3> backward{};
  if (!Runs(image, cx, cy, dx, dy, forward) ||
      !Runs(image, cx, cy, -dx, -dy, backward)) {
    return kBroken;
  }
  const std::array<int32_t, 5> runs = {
      backward[2], backward[1], backward[0] + forward[0] - 1,
      forward[1],  forward[2],
  };
  constexpr std::array<int32_t, 5> kRatios = {1, 1, 3, 1, 1};
  return Deviation(runs, kRatios);
}

int32_t AlignmentDeviation(const raster::Raster& image, int32_t cx, int32_t cy,
                           int32_t dx, int32_t dy) {
  std::array<int32_t, 2> forward{};
  std::array<int32_t, 2> backward{};
  if (!Runs(image, cx, cy, dx, dy, forward) ||
      !Runs(image, cx, cy, -dx, -dy, backward)) {
    return kBroken;
  }
  const std::array<int32_t, 3> runs = {
      backward[1],
      backward[0] + forward[0] - 1,
      forward[1],
  };
  constexpr std::array<int32_t, 3> kRatios = {1, 1, 1};
  return Deviation(runs, kRatios);
}

int32_t TimingDeviation(const raster::Raster& image, int32_t x, int32_t y,
                        int32_t dx, int32_t dy, int32_t length, int32_t ppm,
                        int32_t dark_runs) {
  std::vector<int32_t> runs;
  std::vector<int> states;
  for (int32_t i = 0; i < length; ++i) {
    const int s = Pixel(image, int64_t{x} + (int64_t{dx} * i),
                        int64_t{y} + (int64_t{dy} * i));
    if (states.empty() || states.back() != s) {
      states.push_back(s);
      runs.push_back(0);
    }
    ++runs.back();
  }
  std::size_t first = 0;
  std::size_t last = runs.size();
  if (first < last && states[first] == 0) {
    ++first;
  }
  if (last > first && states[last - 1] == 0) {
    --last;
  }
  int32_t dark = 0;
  int64_t worst = 0;
  for (std::size_t i = first; i < last; ++i) {
    dark += states[i];
    const int64_t error = runs[i] - ppm;
    worst = std::max(worst, ((error < 0 ? -error : error) * 1000) / ppm);
  }
  if (dark != dark_runs) {
    return kBroken;
  }
  return static_cast<int32_t>(std::min<int64_t>(worst, kBroken));
}

}
