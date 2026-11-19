/* SPDX-License-Identifier: Apache-2.0 */
#include <gtest/gtest.h>

#include <cstdint>
#include <cstdio>

#include "encoder/encoder.h"
#include "geometry/builder.h"
#include "raster/rasterizer.h"
#include "roles/roles.h"
#include "style_catalog.h"
#include "test_support.h"

namespace quail::geometry {
namespace {

encoder::QrCode Code(const std::string& text, encoder::EccLevel ecc) {
  encoder::EncodeOptions options;
  options.ecc = ecc;
  return encoder::EncodeText(test::Bytes(text), options).value();
}

TEST(Geometry, DataModuleCentresFollowTheMatrixForEveryStyle) {
  const auto code =
      Code("Centres follow the matrix 0123456789", encoder::EccLevel::kMedium);
  const auto info = roles::Classify(code.version);
  for (const auto& style : test::StyleCatalog()) {
    Geometry g;
    ASSERT_TRUE(BuildGeometry(code, style.options, g)) << style.name;
    constexpr int32_t kPpm = 8;
    const raster::Raster image = raster::Rasterize(g, kPpm);
    const int32_t origin = (g.width / kUnit - code.size) / 2;
    for (int y = 0; y < code.size; ++y) {
      for (int x = 0; x < code.size; ++x) {
        const auto i = static_cast<std::size_t>((y * code.size) + x);
        if (info[i].role != roles::Role::kData) {
          continue;
        }
        const int px = ((origin + x) * kPpm) + (kPpm / 2);
        const int py = ((origin + y) * kPpm) + (kPpm / 2);
        const bool dark =
            image.gray[static_cast<std::size_t>((py * image.width) + px)] < 128;
        ASSERT_EQ(dark, code.modules[i] != 0)
            << style.name << " at " << x << "," << y;
      }
    }
  }
}

bool GappedFinder(const GeometryOptions& o) {
  const bool gapped = o.data.shape != ModuleShape::kSquare &&
                      o.data.shape != ModuleShape::kConnected &&
                      o.data.shape != ModuleShape::kLiquid;
  return gapped && o.finder_frame.shape == EyeShape::kAsData;
}

TEST(Geometry, ZxingReadsEveryStyleInsideTheEnvelope) {
  const std::string text = "quail styled https://example.com/?id=42";
  int read = 0;
  int outside = 0;
  int outside_read = 0;
  for (const auto& style : test::StyleCatalog()) {
    for (const auto ecc : {encoder::EccLevel::kLow, encoder::EccLevel::kHigh}) {
      const auto code = Code(text, ecc);
      Geometry g;
      ASSERT_TRUE(BuildGeometry(code, style.options, g));
      const test::Decoded decoded = test::DecodeRaster(raster::Rasterize(g, 6));
      if (decoded.ok) {
        EXPECT_EQ(decoded.bytes, test::Bytes(text)) << style.name;
      }
      if (GappedFinder(style.options)) {
        ++outside;
        outside_read += decoded.ok ? 1 : 0;
        continue;
      }
      EXPECT_TRUE(decoded.ok)
          << style.name << " level " << static_cast<int>(ecc);
      read += decoded.ok ? 1 : 0;
    }
  }
  std::printf(
      "inside the envelope: %d read; finders drawn as gapped modules: "
      "%d of %d read\n",
      read, outside_read, outside);
}

TEST(Geometry, RejectsInvalidOptions) {
  const auto code = Code("x", encoder::EccLevel::kLow);
  Geometry g;
  GeometryOptions o;
  o.quiet_zone = -1;
  EXPECT_FALSE(BuildGeometry(code, o, g));
  o = {};
  o.data.radius = kUnit;
  EXPECT_FALSE(BuildGeometry(code, o, g));
  o = {};
  o.finder_frame.shape = EyeShape::kDiamond;
  EXPECT_FALSE(BuildGeometry(code, o, g));
  o = {};
  o.data.scale = 0;
  EXPECT_FALSE(BuildGeometry(code, o, g));
}

TEST(Geometry, CircleSilhouetteContainsTheSymbol) {
  for (int32_t side = 21; side <= 185; ++side) {
    const int32_t m = CircleMargin(side);
    EXPECT_GE(static_cast<int64_t>(side + (2 * m)) * (side + (2 * m)),
              2 * static_cast<int64_t>(side) * side);
    EXPECT_LT(
        static_cast<int64_t>(side + (2 * (m - 1))) * (side + (2 * (m - 1))),
        2 * static_cast<int64_t>(side) * side);
  }
}

}
}
