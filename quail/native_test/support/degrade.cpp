/* SPDX-License-Identifier: Apache-2.0 */
#include "degrade.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <numbers>
#include <random>
#include <utility>
#include <vector>

namespace quail::test {
namespace {

std::size_t At(const Gray& g, int x, int y) {
  return (static_cast<std::size_t>(y) * static_cast<std::size_t>(g.width)) +
         static_cast<std::size_t>(x);
}

}

Gray FromRaster(const raster::Raster& r) {
  return {.width = r.width, .height = r.height, .pixels = r.gray};
}

Gray WithMargin(const Gray& image, int margin, uint8_t light) {
  Gray out{.width = image.width + (2 * margin),
           .height = image.height + (2 * margin),
           .pixels = {}};
  out.pixels.assign(static_cast<std::size_t>(out.width * out.height), light);
  Paste(image, out, margin, margin);
  return out;
}

void BoxBlur(Gray& image, int radius) {
  if (radius <= 0) {
    return;
  }
  const std::vector<uint8_t> src = image.pixels;
  for (int y = 0; y < image.height; ++y) {
    for (int x = 0; x < image.width; ++x) {
      int sum = 0;
      int count = 0;
      for (int dy = -radius; dy <= radius; ++dy) {
        for (int dx = -radius; dx <= radius; ++dx) {
          const int sx = std::clamp(x + dx, 0, image.width - 1);
          const int sy = std::clamp(y + dy, 0, image.height - 1);
          sum += src[At(image, sx, sy)];
          ++count;
        }
      }
      image.pixels[At(image, x, y)] = static_cast<uint8_t>(sum / count);
    }
  }
}

void AddNoise(Gray& image, int amplitude, std::mt19937_64& rng) {
  const auto span = static_cast<uint64_t>((2 * amplitude) + 1);
  for (uint8_t& p : image.pixels) {
    const int n = static_cast<int>(rng() % span) - amplitude;
    p = static_cast<uint8_t>(std::clamp(static_cast<int>(p) + n, 0, 255));
  }
}

void Remap(Gray& image, int dark, int light) {
  for (uint8_t& p : image.pixels) {
    p = static_cast<uint8_t>(dark + (((light - dark) * p) / 255));
  }
}

void Glare(Gray& image, int cx, int cy, int radius) {
  for (int y = 0; y < image.height; ++y) {
    for (int x = 0; x < image.width; ++x) {
      const double d =
          std::hypot(static_cast<double>(x - cx), static_cast<double>(y - cy));
      const double w = std::clamp(1.5 - (d / radius), 0.0, 1.0);
      uint8_t& p = image.pixels[At(image, x, y)];
      p = static_cast<uint8_t>(std::lround((p * (1 - w)) + (255 * w)));
    }
  }
}

void Invert(Gray& image) {
  for (uint8_t& p : image.pixels) {
    p = static_cast<uint8_t>(255 - p);
  }
}

void Mirror(Gray& image) {
  for (int y = 0; y < image.height; ++y) {
    for (int x = 0; x < image.width / 2; ++x) {
      std::swap(image.pixels[At(image, x, y)],
                image.pixels[At(image, image.width - 1 - x, y)]);
    }
  }
}

void Damage(Gray& image, int x, int y, int size, std::mt19937_64& rng) {
  for (int dy = 0; dy < size; ++dy) {
    for (int dx = 0; dx < size; ++dx) {
      if (x + dx < image.width && y + dy < image.height) {
        image.pixels[At(image, x + dx, y + dy)] =
            static_cast<uint8_t>(rng() % 256);
      }
    }
  }
}

Gray Warp(const Gray& src, const std::array<double, 9>& h, int width,
          int height, uint8_t fill) {
  Gray out{.width = width, .height = height, .pixels = {}};
  out.pixels.assign(static_cast<std::size_t>(width * height), fill);
  for (int y = 0; y < height; ++y) {
    for (int x = 0; x < width; ++x) {
      const double w = (h[6] * x) + (h[7] * y) + h[8];
      const double sx = ((h[0] * x) + (h[1] * y) + h[2]) / w;
      const double sy = ((h[3] * x) + (h[4] * y) + h[5]) / w;
      const int x0 = static_cast<int>(std::floor(sx));
      const int y0 = static_cast<int>(std::floor(sy));
      if (x0 < 0 || y0 < 0 || x0 + 1 >= src.width || y0 + 1 >= src.height) {
        continue;
      }
      const double fx = sx - x0;
      const double fy = sy - y0;
      const double v = (src.pixels[At(src, x0, y0)] * (1 - fx) * (1 - fy)) +
                       (src.pixels[At(src, x0 + 1, y0)] * fx * (1 - fy)) +
                       (src.pixels[At(src, x0, y0 + 1)] * (1 - fx) * fy) +
                       (src.pixels[At(src, x0 + 1, y0 + 1)] * fx * fy);
      out.pixels[At(out, x, y)] = static_cast<uint8_t>(std::lround(v));
    }
  }
  return out;
}

std::array<double, 9> HomographyFromQuads(const std::array<double, 8>& from,
                                          const std::array<double, 8>& to) {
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
  std::array<double, 9> h{};
  for (std::size_t i = 0; i < 8; ++i) {
    h.at(i) = m.at(i).at(8) / m.at(i).at(i);
  }
  h[8] = 1;
  return h;
}

std::array<double, 9> RotationAbout(double degrees, int width, int height) {
  const double a = degrees * std::numbers::pi / 180;
  const double c = std::cos(a);
  const double s = std::sin(a);
  const double cx = width / 2.0;
  const double cy = height / 2.0;
  return {c, s, cx - (c * cx) - (s * cy), -s, c, cy + (s * cx) - (c * cy), 0,
          0, 1};
}

}
