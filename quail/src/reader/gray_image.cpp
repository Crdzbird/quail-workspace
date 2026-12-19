/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/gray_image.h"

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <vector>

#include "ImageView.h"
#include "reader/luma.h"

namespace quail::reader {
namespace {

/// The mean of each `factor` by `factor` block of `luma`.
void ScaleDown(const Luma& luma, int factor, GrayImage& g) {
  const int area = factor * factor;
  const int used = g.width * factor;
  std::vector<uint8_t> line(static_cast<std::size_t>(used));
  std::vector<int32_t> sums(static_cast<std::size_t>(g.width));
  auto out = g.pixels.begin();
  for (int y = 0; y < g.height; ++y) {
    std::ranges::fill(sums, 0);
    for (int dy = 0; dy < factor; ++dy) {
      luma.Row((y * factor) + dy, used, line.data());
      const uint8_t* p = line.data();
      for (int32_t& sum : sums) {
        for (int dx = 0; dx < factor; ++dx) {
          sum += *p++;
        }
      }
    }
    for (const int32_t sum : sums) {
      *out++ = static_cast<uint8_t>(sum / area);
    }
  }
}

/// Slides a window of rows down an image: `sums` holds, per column, the sum
/// of the rows inside.
class RowWindow {
 public:
  RowWindow(const GrayImage& g, int radius)
      : image_(&g),
        radius_(radius),
        sums_(static_cast<std::size_t>(g.width), 0) {
    for (int y = 0; y < std::min(radius, g.height); ++y) {
      Add(y, 1);
    }
  }

  /// Centres the window on row `y`, the one after the last call's. Returns
  /// how many rows it holds.
  int MoveTo(int y) {
    if (y + radius_ < image_->height) {
      Add(y + radius_, 1);
    }
    if (y - radius_ > 0) {
      Add(y - radius_ - 1, -1);
    }
    return std::min(y + radius_, image_->height - 1) -
           std::max(y - radius_, 0) + 1;
  }

  [[nodiscard]] const std::vector<int32_t>& sums() const { return sums_; }

 private:
  void Add(int y, int32_t sign) {
    const uint8_t* row =
        image_->pixels.data() +
        (static_cast<std::size_t>(y) * static_cast<std::size_t>(image_->width));
    for (std::size_t x = 0; x < sums_.size(); ++x) {
      sums_[x] += sign * row[x];
    }
  }

  const GrayImage* image_;
  int radius_;
  std::vector<int32_t> sums_;
};

}

GrayImage ToGray(const ZXing::ImageView& view, int factor) {
  GrayImage g{
      .width = view.width() / factor,
      .height = view.height() / factor,
      .pixels = {},
  };
  const auto width = static_cast<std::size_t>(g.width);
  g.pixels.resize(width * static_cast<std::size_t>(g.height));
  const Luma luma(view);
  if (factor > 1) {
    ScaleDown(luma, factor, g);
    return g;
  }
  for (int y = 0; y < g.height; ++y) {
    luma.Row(y, g.width,
             g.pixels.data() + (static_cast<std::size_t>(y) * width));
  }
  return g;
}

std::array<std::vector<uint8_t>, 2> Binarize(const GrayImage& g, int radius) {
  std::vector<uint8_t> dark(g.pixels.size());
  std::vector<uint8_t> light(g.pixels.size());
  const auto width = static_cast<std::size_t>(g.width);
  const auto reach = static_cast<std::size_t>(radius);
  std::vector<int32_t> before(width + 1, 0);
  std::vector<int32_t> sums(width);
  std::vector<int32_t> counts(width);
  RowWindow window(g, radius);
  for (int y = 0; y < g.height; ++y) {
    const int rows = window.MoveTo(y);
    for (std::size_t x = 0; x < width; ++x) {
      before[x + 1] = before[x] + window.sums()[x];
    }
    for (std::size_t x = 0; x < width; ++x) {
      const std::size_t from = x > reach ? x - reach : 0;
      const std::size_t to = std::min(x + reach + 1, width);
      sums[x] = before[to] - before[from];
      counts[x] = static_cast<int32_t>(to - from) * rows;
    }
    const std::size_t row = static_cast<std::size_t>(y) * width;
    const uint8_t* p = g.pixels.data() + row;
    uint8_t* d = dark.data() + row;
    uint8_t* l = light.data() + row;
    for (std::size_t x = 0; x < width; ++x) {
      const int32_t pixel = 25 * p[x] * counts[x];
      const int32_t mean = 23 * sums[x];
      d[x] = pixel < mean ? 1 : 0;
      l[x] = pixel > mean + (2 * 255 * counts[x]) ? 1 : 0;
    }
  }
  return {std::move(dark), std::move(light)};
}

std::vector<uint8_t> Grow(const std::vector<uint8_t>& binary, int width) {
  const auto w = static_cast<std::size_t>(width);
  const std::size_t height = binary.size() / w;
  std::vector<uint8_t> wide(binary);
  for (std::size_t y = 0; y < height; ++y) {
    const uint8_t* from = binary.data() + (y * w);
    uint8_t* to = wide.data() + (y * w);
    for (std::size_t x = 0; x + 1 < w; ++x) {
      to[x] |= from[x + 1];
    }
    for (std::size_t x = 1; x < w; ++x) {
      to[x] |= from[x - 1];
    }
  }
  std::vector<uint8_t> out(wide);
  for (std::size_t i = w; i < out.size(); ++i) {
    out[i] |= wide[i - w];
  }
  for (std::size_t i = 0; i + w < out.size(); ++i) {
    out[i] |= wide[i + w];
  }
  return out;
}

}
