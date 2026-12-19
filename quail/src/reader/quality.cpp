/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/quality.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <vector>

#include "ImageView.h"
#include "reader/luma.h"

namespace quail::reader {
namespace {

/// Sums and the number of samples behind them.
struct Mean {
  int64_t sum = 0;
  int64_t count = 0;
};

/// What one pass over the samples collects.
struct Samples {
  std::array<int64_t, 256> histogram{};
  std::vector<Mean> tiles;
  Mean laplacian;
};

/// Reads every `step`-th pixel of every `step`-th row of a `w` by `h` image
/// cut into tiles of `tile` pixels.
Samples Collect(const ZXing::ImageView& view, int w, int h, int step,
                int tile) {
  const int tiles_x = (w + tile - 1) / tile;
  const int tiles_y = (h + tile - 1) / tile;
  Samples out;
  out.tiles.resize(static_cast<std::size_t>(tiles_x) *
                   static_cast<std::size_t>(tiles_y));
  const Luma luma(view);
  for (int y = 0; y < h; y += step) {
    Mean* tiles = out.tiles.data() + (static_cast<std::ptrdiff_t>(y / tile) *
                                      static_cast<std::ptrdiff_t>(tiles_x));
    const bool inside = y >= 1 && y + 1 < h;
    for (int left = 0; left < w; left += tile, ++tiles) {
      const int right = std::min(left + tile, w);
      /// The first sample at or after the tile's left side.
      for (int x = (left + step - 1) / step * step; x < right; x += step) {
        const int c = luma(x, y);
        out.histogram[static_cast<std::size_t>(c)] += 1;
        tiles->sum += c;
        tiles->count += 1;
        if (inside && x >= 1 && x + 1 < w) {
          const int64_t l = luma(x - 1, y) + luma(x + 1, y) + luma(x, y - 1) +
                            luma(x, y + 1) - (4 * c);
          out.laplacian.sum += l * l;
          out.laplacian.count += 1;
        }
      }
    }
  }
  return out;
}

}

Quality Measure(const ZXing::ImageView& view) {
  const int w = view.width();
  const int h = view.height();
  const double area = static_cast<double>(w) * h;
  const int step =
      std::max(1, static_cast<int>(std::ceil(std::sqrt(area / 250000.0))));
  const int tile = std::max(16, 4 * step);
  const Samples samples = Collect(view, w, h, step, tile);
  Quality q;
  Mean all;
  int64_t washed = 0;
  for (const Mean& t : samples.tiles) {
    all.sum += t.sum;
    all.count += t.count;
    washed += t.count > 0 && t.sum >= 245 * t.count ? 1 : 0;
  }
  if (all.count == 0) {
    return q;
  }
  int64_t seen = 0;
  int low = -1;
  int high = 255;
  for (int i = 0; i < 256; ++i) {
    seen += samples.histogram.at(static_cast<std::size_t>(i));
    if (low < 0 && seen * 20 >= all.count) {
      low = i;
    }
    if (seen * 20 >= all.count * 19) {
      high = i;
      break;
    }
  }
  q.contrast = high - low;
  q.sharpness = samples.laplacian.count == 0 || q.contrast <= 0
                    ? 0
                    : static_cast<double>(samples.laplacian.sum) /
                          static_cast<double>(samples.laplacian.count) /
                          (q.contrast * q.contrast);
  q.brightness = static_cast<double>(all.sum) / static_cast<double>(all.count);
  q.glare =
      static_cast<double>(washed) / static_cast<double>(samples.tiles.size());
  return q;
}

}
