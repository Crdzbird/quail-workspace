/* SPDX-License-Identifier: Apache-2.0 */
#include "logo_render.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <vector>

#include "geometry/builder.h"
#include "roles/roles.h"

namespace quail::test {
namespace {

constexpr int kQuiet = 4;

void Blur(raster::Raster& image, int radius) {
  if (radius <= 0) {
    return;
  }
  const std::vector<uint8_t> source = image.gray;
  for (int y = 0; y < image.height; ++y) {
    for (int x = 0; x < image.width; ++x) {
      int sum = 0;
      int count = 0;
      for (int dy = -radius; dy <= radius; ++dy) {
        for (int dx = -radius; dx <= radius; ++dx) {
          const int sx = std::clamp(x + dx, 0, image.width - 1);
          const int sy = std::clamp(y + dy, 0, image.height - 1);
          sum += source[static_cast<std::size_t>((sy * image.width) + sx)];
          ++count;
        }
      }
      image.gray[static_cast<std::size_t>((y * image.width) + x)] =
          static_cast<uint8_t>(sum / count);
    }
  }
}

bool InsideLogo(const solver::LogoRequest& logo, int64_t x, int64_t y) {
  const int64_t dx = std::abs(x - logo.center_x);
  const int64_t dy = std::abs(y - logo.center_y);
  if (logo.shape == solver::LogoShape::kCircle) {
    const int64_t r = std::min(logo.width, logo.height) / 2;
    return (dx * dx) + (dy * dy) < r * r;
  }
  const int64_t half_w = logo.width / 2;
  const int64_t half_h = logo.height / 2;
  if (dx >= half_w || dy >= half_h) {
    return false;
  }
  const int64_t r =
      logo.shape == solver::LogoShape::kRoundedRect
          ? std::min<int64_t>(logo.corner_radius, std::min(half_w, half_h))
          : 0;
  const int64_t cx = std::max<int64_t>(0, dx - (half_w - r));
  const int64_t cy = std::max<int64_t>(0, dy - (half_h - r));
  return (cx * cx) + (cy * cy) < r * r || r == 0 || cx == 0 || cy == 0;
}

}

raster::Raster RenderWithLogo(const encoder::QrCode& code,
                              const solver::LogoRequest& logo,
                              const std::vector<uint8_t>& excavated, int ppm,
                              const Degradation& degradation,
                              std::mt19937_64& rng) {
  geometry::GeometryOptions options;
  options.quiet_zone = kQuiet;
  options.hidden = excavated;
  geometry::Geometry g;
  geometry::BuildGeometry(code, options, g);
  raster::Raster image = raster::Rasterize(g, ppm);
  const int64_t unit = geometry::kUnit;
  const int64_t origin = static_cast<int64_t>(kQuiet) * unit;
  const auto info = roles::Classify(code.version);
  for (int y = 0; y < image.height; ++y) {
    for (int x = 0; x < image.width; ++x) {
      const int64_t ux =
          ((((2 * static_cast<int64_t>(x)) + 1) * unit) / (2 * ppm)) - origin;
      const int64_t uy =
          ((((2 * static_cast<int64_t>(y)) + 1) * unit) / (2 * ppm)) - origin;
      const int64_t mx = ux >= 0 ? ux / unit : -1;
      const int64_t my = uy >= 0 ? uy / unit : -1;
      const bool kept =
          mx >= 0 && my >= 0 && mx < code.size && my < code.size &&
          (info[static_cast<std::size_t>((my * code.size) + mx)].role ==
               roles::Role::kAlignmentFrame ||
           info[static_cast<std::size_t>((my * code.size) + mx)].role ==
               roles::Role::kAlignmentBall);
      if (InsideLogo(logo, ux, uy) && !kept) {
        image.gray[static_cast<std::size_t>((y * image.width) + x)] =
            static_cast<uint8_t>(rng() % 256);
      }
    }
  }
  Blur(image, degradation.blur_radius);
  for (uint8_t& p : image.gray) {
    const int noise =
        static_cast<int>(rng() %
                         static_cast<uint64_t>((2 * degradation.noise) + 1)) -
        degradation.noise;
    p = static_cast<uint8_t>(std::clamp(static_cast<int>(p) + noise, 0, 255));
  }
  return image;
}

}
