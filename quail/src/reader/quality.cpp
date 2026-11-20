/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/quality.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <vector>

#include "ImageView.h"

namespace quail::reader {
namespace {

int Luma(const ZXing::ImageView& v, int x, int y) {
  const uint8_t* p = v.data(x, y);
  const auto f = static_cast<uint32_t>(v.format());
  if (((f >> 24U) & 0xFFU) < 3) {
    return p[0];
  }
  return static_cast<int>(((p[(f >> 16U) & 0xFFU] * 306U) +
                           (p[(f >> 8U) & 0xFFU] * 601U) +
                           (p[f & 0xFFU] * 117U)) >>
                          10U);
}

}

Quality Measure(const ZXing::ImageView& view) {
  const int w = view.width();
  const int h = view.height();
  const double area = static_cast<double>(w) * h;
  const int step =
      std::max(1, static_cast<int>(std::ceil(std::sqrt(area / 250000.0))));
  const int tile = std::max(16, 4 * step);
  const int tiles_x = (w + tile - 1) / tile;
  const int tiles_y = (h + tile - 1) / tile;
  std::vector<int64_t> tile_sum(
      static_cast<std::size_t>(tiles_x) * static_cast<std::size_t>(tiles_y), 0);
  std::vector<int64_t> tile_count(tile_sum.size(), 0);
  std::array<int64_t, 256> histogram{};
  int64_t count = 0;
  int64_t sum = 0;
  double laplacian = 0;
  int64_t lap_count = 0;
  for (int y = 0; y < h; y += step) {
    for (int x = 0; x < w; x += step) {
      const int c = Luma(view, x, y);
      histogram.at(static_cast<std::size_t>(c)) += 1;
      sum += c;
      const auto t = (static_cast<std::size_t>(y / tile) *
                      static_cast<std::size_t>(tiles_x)) +
                     static_cast<std::size_t>(x / tile);
      tile_sum[t] += c;
      tile_count[t] += 1;
      ++count;
      if (x >= 1 && y >= 1 && x + 1 < w && y + 1 < h) {
        const int n = Luma(view, x - 1, y) + Luma(view, x + 1, y) +
                      Luma(view, x, y - 1) + Luma(view, x, y + 1);
        const int l = n - (4 * c);
        laplacian += static_cast<double>(l) * l;
        ++lap_count;
      }
    }
  }
  Quality q;
  if (count == 0) {
    return q;
  }
  int64_t seen = 0;
  int low = -1;
  int high = 255;
  for (int i = 0; i < 256; ++i) {
    seen += histogram.at(static_cast<std::size_t>(i));
    if (low < 0 && seen * 20 >= count) {
      low = i;
    }
    if (seen * 20 >= count * 19) {
      high = i;
      break;
    }
  }
  q.contrast = high - low;
  q.sharpness = lap_count == 0 || q.contrast <= 0
                    ? 0
                    : laplacian / static_cast<double>(lap_count) /
                          (q.contrast * q.contrast);
  q.brightness = static_cast<double>(sum) / static_cast<double>(count);
  int64_t washed = 0;
  for (std::size_t t = 0; t < tile_sum.size(); ++t) {
    washed += tile_count[t] > 0 && tile_sum[t] >= 245 * tile_count[t] ? 1 : 0;
  }
  q.glare = static_cast<double>(washed) / static_cast<double>(tile_sum.size());
  return q;
}

}
