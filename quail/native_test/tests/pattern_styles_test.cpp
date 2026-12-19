/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/pattern_styles.h"

#include <gtest/gtest.h>

#include <array>
#include <cstddef>
#include <cstdint>
#include <vector>

#include "analyzer/envelope.h"
#include "encoder/encoder.h"
#include "geometry/builder.h"
#include "geometry/path_ir.h"
#include "raster/rasterizer.h"
#include "test_support.h"

namespace quail::geometry {
namespace {

constexpr int32_t kPpm = 8;

encoder::QrCode Code() {
  encoder::EncodeOptions options;
  options.min_version = 4;
  return encoder::EncodeText(test::Bytes("https://example.com/patterns"),
                             options)
      .value();
}

GeometryOptions With(PatternStyle style, int32_t dark = 1050,
                     bool finders = false) {
  GeometryOptions o;
  o.pattern = {
      .style = style,
      .pitch = style == PatternStyle::kHalftone ? kUnit / 2 : kUnit / 3,
      .light = 120,
      .dark = dark,
      .patterned_finders = finders};
  return o;
}

const Layer* Find(const Geometry& g, LayerRole role) {
  for (const Layer& l : g.layers) {
    if (l.role == role) {
      return &l;
    }
  }
  return nullptr;
}

/// Mean ink, 0 to 255, over the middle half of module (x, y) of a square
/// code with a quiet zone of 4.
int Ink(const raster::Raster& r, int32_t x, int32_t y) {
  int sum = 0;
  int n = 0;
  for (int32_t py = ((y + 4) * kPpm) + 2; py < ((y + 5) * kPpm) - 2; ++py) {
    for (int32_t px = ((x + 4) * kPpm) + 2; px < ((x + 5) * kPpm) - 2; ++px) {
      sum += 255 - r.gray.at((static_cast<std::size_t>(py) *
                              static_cast<std::size_t>(r.width)) +
                             static_cast<std::size_t>(px));
      ++n;
    }
  }
  return sum / n;
}

constexpr std::array<PatternStyle, 7> kStyles = {
    PatternStyle::kSpiral,    PatternStyle::kConcentric,
    PatternStyle::kWaveLines, PatternStyle::kRosette,
    PatternStyle::kMandala,   PatternStyle::kOpArt,
    PatternStyle::kHalftone,
};

TEST(Patterns, EveryStyleBuildsTheSameNonZeroRibbonsTwice) {
  const encoder::QrCode code = Code();
  for (const PatternStyle style : kStyles) {
    Geometry a;
    Geometry b;
    ASSERT_TRUE(BuildGeometry(code, With(style), a));
    ASSERT_TRUE(BuildGeometry(code, With(style), b));
    EXPECT_EQ(SerializeIr(a), SerializeIr(b));
    const Layer* data = Find(a, LayerRole::kData);
    ASSERT_NE(data, nullptr);
    EXPECT_TRUE(data->nonzero);
    for (std::size_t i = 0; i < data->path.points().size(); ++i) {
      EXPECT_GE(data->path.points()[i], 0);
      EXPECT_LE(data->path.points()[i], a.width);
    }
  }
}

TEST(Patterns, DarkModulesAreInkAndLightModulesPaper) {
  const encoder::QrCode code = Code();
  for (const PatternStyle style : kStyles) {
    Geometry g;
    ASSERT_TRUE(BuildGeometry(code, With(style), g));
    const raster::Raster r = raster::Rasterize(g, kPpm);
    int wrong = 0;
    for (int32_t y = 0; y < code.size; ++y) {
      for (int32_t x = 0; x < code.size; ++x) {
        const bool dark = code.modules[(static_cast<std::size_t>(y) *
                                        static_cast<std::size_t>(code.size)) +
                                       static_cast<std::size_t>(x)] != 0;
        const int ink = Ink(r, x, y);
        wrong += (dark ? ink < 180 : ink > 75) ? 1 : 0;
      }
    }
    EXPECT_EQ(wrong, 0) << static_cast<int>(style);
    EXPECT_TRUE(test::DecodeRaster(raster::Rasterize(g, 6)).ok)
        << static_cast<int>(style);
  }
}

TEST(Patterns, LogoModulesAndSolidFindersStayEmpty) {
  const encoder::QrCode code = Code();
  GeometryOptions o = With(PatternStyle::kSpiral, 900);
  o.hidden.assign(
      static_cast<std::size_t>(code.size) * static_cast<std::size_t>(code.size),
      0);
  const int32_t mid = code.size / 2;
  for (int32_t y = mid - 2; y <= mid + 2; ++y) {
    for (int32_t x = mid - 2; x <= mid + 2; ++x) {
      o.hidden[(static_cast<std::size_t>(y) *
                static_cast<std::size_t>(code.size)) +
               static_cast<std::size_t>(x)] = 1;
    }
  }
  Geometry g;
  ASSERT_TRUE(BuildGeometry(code, o, g));
  const raster::Raster r = raster::Rasterize(g, kPpm);
  EXPECT_EQ(Ink(r, mid, mid), 0);
  EXPECT_EQ(Ink(r, 1, 3), 0);
  o.pattern.patterned_finders = true;
  ASSERT_TRUE(BuildGeometry(code, o, g));
  EXPECT_GT(Ink(raster::Rasterize(g, kPpm), 1, 3), 0);
}

TEST(Patterns, RibbonsAndDotsStayOutOfTheQuietZone) {
  const encoder::QrCode code = Code();
  const int32_t from = 4 * kPpm;
  const int32_t to = (4 + code.size) * kPpm;
  for (const PatternStyle style : kStyles) {
    GeometryOptions o = With(style, 1200);
    o.pattern.pitch = kUnit / 4;
    Geometry g;
    ASSERT_TRUE(BuildGeometry(code, o, g));
    const raster::Raster r = raster::Rasterize(g, kPpm);
    int outside = 0;
    for (int32_t y = 0; y < r.height; ++y) {
      for (int32_t x = 0; x < r.width; ++x) {
        const bool quiet = x < from || y < from || x >= to || y >= to;
        const auto i =
            (static_cast<std::size_t>(y) * static_cast<std::size_t>(r.width)) +
            static_cast<std::size_t>(x);
        outside += quiet && r.gray.at(i) != 255 ? 1 : 0;
      }
    }
    EXPECT_EQ(outside, 0) << static_cast<int>(style);
  }
}

TEST(Patterns, DecorationRibbonsGoToTheClippedEdgeLayer) {
  const encoder::QrCode code = Code();
  GeometryOptions o = With(PatternStyle::kConcentric);
  o.silhouette = {.kind = SilhouetteKind::kCircle,
                  .param = 0,
                  .points = {},
                  .fit = SilhouetteFit::kSeamless};
  Geometry g;
  ASSERT_TRUE(BuildGeometry(code, o, g));
  const Layer* edge = Find(g, LayerRole::kDecorationEdge);
  ASSERT_NE(edge, nullptr);
  EXPECT_TRUE(edge->nonzero);
  EXPECT_EQ(Find(g, LayerRole::kDecoration), nullptr);
  EXPECT_TRUE(test::DecodeRaster(raster::Rasterize(g, 6)).ok);
}

TEST(Patterns, TheEnvelopeTakesOnlyTheMeasuredSettings) {
  const auto inside = [](PatternStyle style, int32_t pitch, int32_t dark,
                         bool finders, int32_t light = 120) {
    GeometryOptions o;
    o.pattern = {.style = style,
                 .pitch = pitch,
                 .light = light,
                 .dark = dark,
                 .patterned_finders = finders};
    return (analyzer::CheckEnvelope(o, {}) & analyzer::kViolationDataShape) ==
           0;
  };
  for (const PatternStyle style : kStyles) {
    if (style == PatternStyle::kHalftone) {
      continue;
    }
    EXPECT_TRUE(inside(style, kUnit / 4, 1050, false));
    EXPECT_FALSE(inside(style, kUnit / 4, 1049, false));
    EXPECT_FALSE(inside(style, (kUnit / 4) + 1, 1050, false));
    EXPECT_FALSE(inside(style, kUnit / 4, 1050, true));
    EXPECT_FALSE(inside(style, kUnit / 4, 1050, false, 121));
  }
  const auto dots = PatternStyle::kHalftone;
  EXPECT_TRUE(inside(dots, kUnit / 3, 900, true));
  EXPECT_FALSE(inside(dots, (kUnit / 3) + 1, 900, true));
  EXPECT_TRUE(inside(dots, kUnit / 2, 900, false));
  EXPECT_FALSE(inside(dots, (kUnit / 2) + 1, 900, false));
  EXPECT_FALSE(inside(dots, kUnit / 3, 899, false));
  GeometryOptions plain;
  plain.data.scale = (kUnit * 7) / 10;
  plain.pattern = {.style = PatternStyle::kSpiral, .pitch = kUnit / 4};
  EXPECT_EQ(analyzer::CheckEnvelope(plain, {}) & analyzer::kViolationDataShape,
            0U);
}

TEST(Patterns, OutOfRangeOptionsAreRefused) {
  const encoder::QrCode code = Code();
  Geometry g;
  for (const auto& bad : {
           PatternSpec{.style = PatternStyle::kSpiral, .pitch = 255},
           PatternSpec{.style = PatternStyle::kSpiral, .pitch = 1025},
           PatternSpec{.style = PatternStyle::kSpiral, .light = 1201},
           PatternSpec{.style = PatternStyle::kSpiral, .dark = -1},
           PatternSpec{.style = static_cast<PatternStyle>(8)},
       }) {
    GeometryOptions o;
    o.pattern = bad;
    EXPECT_FALSE(BuildGeometry(code, o, g));
  }
}

}
}
