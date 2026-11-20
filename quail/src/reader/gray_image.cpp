/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/gray_image.h"

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <vector>

#include "ImageView.h"

namespace quail::reader {
namespace {

std::size_t Index(int w, int x, int y) {
  return (static_cast<std::size_t>(y) * static_cast<std::size_t>(w)) +
         static_cast<std::size_t>(x);
}

uint8_t Luma(const ZXing::ImageView& v, int x, int y) {
  const uint8_t* p = v.data(x, y);
  const auto f = static_cast<uint32_t>(v.format());
  const int channels = static_cast<int>((f >> 24U) & 0xFFU);
  if (channels < 3) {
    return p[0];
  }
  const uint8_t r = p[(f >> 16U) & 0xFFU];
  const uint8_t g = p[(f >> 8U) & 0xFFU];
  const uint8_t b = p[f & 0xFFU];
  return static_cast<uint8_t>(((r * 306U) + (g * 601U) + (b * 117U)) >> 10U);
}

}

uint8_t PixelAt(const GrayImage& g, int x, int y) {
  return g.pixels[Index(g.width, std::clamp(x, 0, g.width - 1),
                        std::clamp(y, 0, g.height - 1))];
}

double SampleBilinear(const GrayImage& g, double x, double y) {
  const int x0 = static_cast<int>(std::floor(x - 0.5));
  const int y0 = static_cast<int>(std::floor(y - 0.5));
  if (x0 < -1 || y0 < -1 || x0 >= g.width || y0 >= g.height) {
    return -1;
  }
  const double fx = x - 0.5 - x0;
  const double fy = y - 0.5 - y0;
  return (PixelAt(g, x0, y0) * (1 - fx) * (1 - fy)) +
         (PixelAt(g, x0 + 1, y0) * fx * (1 - fy)) +
         (PixelAt(g, x0, y0 + 1) * (1 - fx) * fy) +
         (PixelAt(g, x0 + 1, y0 + 1) * fx * fy);
}

double LocalMean(const GrayImage& g, int x, int y, int radius) {
  const int x0 = std::clamp(x - radius, 0, g.width - 1);
  const int y0 = std::clamp(y - radius, 0, g.height - 1);
  const int x1 = std::clamp(x + radius, 0, g.width - 1) + 1;
  const int y1 = std::clamp(y + radius, 0, g.height - 1) + 1;
  const auto w = static_cast<std::size_t>(g.width) + 1;
  const auto at = [&](int ix, int iy) {
    return g.integral[(static_cast<std::size_t>(iy) * w) +
                      static_cast<std::size_t>(ix)];
  };
  const int64_t sum = at(x1, y1) - at(x0, y1) - at(x1, y0) + at(x0, y0);
  return static_cast<double>(sum) / static_cast<double>((x1 - x0) * (y1 - y0));
}

GrayImage ToGray(const ZXing::ImageView& view, int factor, bool invert) {
  GrayImage g;
  g.width = view.width() / factor;
  g.height = view.height() / factor;
  g.pixels.resize(static_cast<std::size_t>(g.width) *
                  static_cast<std::size_t>(g.height));
  for (int y = 0; y < g.height; ++y) {
    for (int x = 0; x < g.width; ++x) {
      int sum = 0;
      for (int dy = 0; dy < factor; ++dy) {
        for (int dx = 0; dx < factor; ++dx) {
          sum += Luma(view, (x * factor) + dx, (y * factor) + dy);
        }
      }
      const int v = sum / (factor * factor);
      g.pixels[Index(g.width, x, y)] =
          static_cast<uint8_t>(invert ? 255 - v : v);
    }
  }
  const auto w = static_cast<std::size_t>(g.width) + 1;
  g.integral.assign(w * (static_cast<std::size_t>(g.height) + 1), 0);
  for (int y = 0; y < g.height; ++y) {
    int64_t row = 0;
    for (int x = 0; x < g.width; ++x) {
      row += g.pixels[Index(g.width, x, y)];
      g.integral[((static_cast<std::size_t>(y) + 1) * w) +
                 static_cast<std::size_t>(x) + 1] =
          g.integral[(static_cast<std::size_t>(y) * w) +
                     static_cast<std::size_t>(x) + 1] +
          row;
    }
  }
  return g;
}

std::vector<uint8_t> Binarize(const GrayImage& g, int radius, int grow) {
  std::vector<uint8_t> bin(g.pixels.size(), 0);
  for (int y = 0; y < g.height; ++y) {
    for (int x = 0; x < g.width; ++x) {
      bin[Index(g.width, x, y)] =
          PixelAt(g, x, y) < 0.92 * LocalMean(g, x, y, radius) ? 1 : 0;
    }
  }
  if (grow <= 0) {
    return bin;
  }
  std::vector<uint8_t> out(bin.size(), 0);
  for (int y = 0; y < g.height; ++y) {
    for (int x = 0; x < g.width; ++x) {
      bool any = false;
      for (int dy = -grow; dy <= grow && !any; ++dy) {
        for (int dx = -grow; dx <= grow && !any; ++dx) {
          const int sx = x + dx;
          const int sy = y + dy;
          any = sx >= 0 && sy >= 0 && sx < g.width && sy < g.height &&
                bin[Index(g.width, sx, sy)] != 0;
        }
      }
      out[Index(g.width, x, y)] = any ? 1 : 0;
    }
  }
  return out;
}

}
