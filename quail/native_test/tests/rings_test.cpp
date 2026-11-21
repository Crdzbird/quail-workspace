/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/rings.h"

#include <gtest/gtest.h>

#include <cmath>
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <numbers>
#include <utility>

#include "encoder/encoder.h"
#include "geometry/builder.h"
#include "geometry/fixed_trig.h"
#include "geometry/path_ir.h"
#include "outlines.h"
#include "raster/rasterizer.h"
#include "test_support.h"

namespace quail::geometry {
namespace {

constexpr int64_t kOne = kOneQ30;

encoder::QrCode Code() {
  encoder::EncodeOptions options;
  options.min_version = 3;
  return encoder::EncodeText(test::Bytes("https://example.com/rings"), options)
      .value();
}

GeometryOptions Rings(SilhouetteSpec outline, int32_t band = 4) {
  GeometryOptions o;
  o.silhouette = std::move(outline);
  o.decoration_pattern = DecorationPattern::kRings;
  o.ring_band = band;
  o.data.scale = (kUnit * 6) / 10;
  return o;
}

SilhouetteSpec Circle() {
  return {.kind = SilhouetteKind::kCircle,
          .param = 0,
          .points = {},
          .fit = SilhouetteFit::kSeamless};
}

const Layer* Find(const Geometry& g, LayerRole role) {
  for (const Layer& l : g.layers) {
    if (l.role == role) {
      return &l;
    }
  }
  return nullptr;
}

TEST(Rings, FixedPointSineMatchesKnownValues) {
  EXPECT_EQ(SinQ30(0), 0);
  EXPECT_EQ(SinQ30(kTurn / 4), kOne);
  EXPECT_EQ(CosQ30(0), kOne);
  EXPECT_EQ(SinQ30(kTurn / 2), 0);
  EXPECT_EQ(SinQ30(-kTurn / 4), -kOne);
  EXPECT_EQ(SinQ30((3 * kTurn) / 4), -kOne);
  EXPECT_NEAR(static_cast<double>(SinQ30(kTurn / 8)),
              0.70710678118654752 * static_cast<double>(kOne), 2000.0);
  for (int32_t a = -kTurn; a <= kTurn; a += 997) {
    const double radians = 2 * std::numbers::pi * a / kTurn;
    EXPECT_NEAR(static_cast<double>(SinQ30(a)),
                std::sin(radians) * static_cast<double>(kOne), 2000.0);
    EXPECT_NEAR(static_cast<double>(CosQ30(a)),
                std::cos(radians) * static_cast<double>(kOne), 2000.0);
  }
  EXPECT_EQ(RoundQ30(kOne + (kOne / 2)), 2);
  EXPECT_EQ(RoundQ30(-kOne - (kOne / 2)), -2);
  EXPECT_EQ(RingMargin(0), 0);
  EXPECT_EQ(RingMargin(4), 3);
}

TEST(Rings, RingsReplaceDecorationModulesAndGrowWithTheBand) {
  const encoder::QrCode code = Code();
  Geometry modules;
  GeometryOptions plain = Rings(Circle());
  plain.decoration_pattern = DecorationPattern::kModules;
  ASSERT_TRUE(BuildGeometry(code, plain, modules));
  int32_t last = 0;
  for (const int32_t band : {0, 4, 8}) {
    Geometry g;
    ASSERT_TRUE(BuildGeometry(code, Rings(Circle(), band), g));
    const Layer* edge = Find(g, LayerRole::kDecorationEdge);
    ASSERT_NE(edge, nullptr);
    EXPECT_FALSE(edge->path.empty());
    EXPECT_EQ(Find(g, LayerRole::kDecoration), nullptr);
    EXPECT_GT(g.width, last);
    last = g.width;
  }
  Geometry band0;
  ASSERT_TRUE(BuildGeometry(code, Rings(Circle(), 0), band0));
  EXPECT_EQ(band0.width, modules.width);
}

TEST(Rings, RingsKeepOneModuleOfLightAroundTheSymbol) {
  const encoder::QrCode code = Code();
  Geometry g;
  ASSERT_TRUE(BuildGeometry(code, Rings(Circle()), g));
  const int32_t ppm = 8;
  const raster::Raster r = raster::Rasterize(g, ppm);
  const int32_t cells = g.width / kUnit;
  const int32_t o = (cells - code.size) / 2;
  int light = 0;
  int checked = 0;
  for (int32_t i = -1; i <= code.size; ++i) {
    for (const auto& [x, y] :
         {std::pair{o + i, o - 1}, std::pair{o + i, o + code.size},
          std::pair{o - 1, o + i}, std::pair{o + code.size, o + i}}) {
      const auto at = (static_cast<std::size_t>((y * ppm) + (ppm / 2)) *
                       static_cast<std::size_t>(r.width)) +
                      static_cast<std::size_t>((x * ppm) + (ppm / 2));
      ++checked;
      light += r.gray.at(at) == 255 ? 1 : 0;
    }
  }
  EXPECT_EQ(light, checked);
}

TEST(Rings, RingCodesDecodeInAnyOutline) {
  const encoder::QrCode code = Code();
  SilhouetteSpec heart{.kind = SilhouetteKind::kPolygon,
                       .param = 0,
                       .points = test::OutlinePoints("heart"),
                       .fit = SilhouetteFit::kSeamless};
  SilhouetteSpec rabbit{.kind = SilhouetteKind::kPolygon,
                        .param = 0,
                        .points = test::OutlinePoints("rabbit"),
                        .fit = SilhouetteFit::kSeamless,
                        .placement = SilhouettePlacement::kWidest};
  for (const auto& outline : {Circle(), heart, rabbit}) {
    Geometry g;
    ASSERT_TRUE(BuildGeometry(code, Rings(outline), g));
    EXPECT_TRUE(test::DecodeRaster(raster::Rasterize(g, 4)).ok);
    Geometry again;
    ASSERT_TRUE(BuildGeometry(code, Rings(outline), again));
    EXPECT_EQ(SerializeIr(g), SerializeIr(again));
  }
}

TEST(Rings, TheSeedChangesTheDashesAndInvalidOptionsFail) {
  const encoder::QrCode code = Code();
  GeometryOptions o = Rings(Circle());
  Geometry a;
  ASSERT_TRUE(BuildGeometry(code, o, a));
  o.decoration_seed = 7;
  Geometry b;
  ASSERT_TRUE(BuildGeometry(code, o, b));
  EXPECT_NE(SerializeIr(a), SerializeIr(b));
  o.ring_band = 33;
  EXPECT_FALSE(BuildGeometry(code, o, b));
}

}
}
