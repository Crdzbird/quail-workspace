/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/rings.h"

#include <gtest/gtest.h>

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <numbers>
#include <string>
#include <tuple>
#include <utility>
#include <vector>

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

using Polyline = std::vector<std::pair<double, double>>;

/// The subpaths of `path` as polylines, each curve split into 16 steps.
std::vector<Polyline> Flatten(const Path& path) {
  std::vector<Polyline> out;
  const auto& pts = path.points();
  std::size_t i = 0;
  double x = 0;
  double y = 0;
  for (const uint8_t verb : path.verbs()) {
    const auto at = [&](std::size_t k) {
      return std::pair{static_cast<double>(pts[i + (2 * k)]),
                       static_cast<double>(pts[i + (2 * k) + 1])};
    };
    switch (static_cast<Verb>(verb)) {
      case Verb::kMove:
        out.emplace_back();
        std::tie(x, y) = at(0);
        out.back().emplace_back(x, y);
        i += 2;
        break;
      case Verb::kLine:
        std::tie(x, y) = at(0);
        out.back().emplace_back(x, y);
        i += 2;
        break;
      case Verb::kQuad: {
        const auto [ax, ay] = at(0);
        const auto [bx, by] = at(1);
        for (int s = 1; s <= 16; ++s) {
          const double t = s / 16.0;
          const double u = 1 - t;
          out.back().emplace_back(
              (u * u * x) + (2 * u * t * ax) + (t * t * bx),
              (u * u * y) + (2 * u * t * ay) + (t * t * by));
        }
        std::tie(x, y) = at(1);
        i += 4;
        break;
      }
      case Verb::kCubic: {
        const auto [ax, ay] = at(0);
        const auto [bx, by] = at(1);
        const auto [cx, cy] = at(2);
        for (int s = 1; s <= 16; ++s) {
          const double t = s / 16.0;
          const double u = 1 - t;
          out.back().emplace_back((u * u * u * x) + (3 * u * u * t * ax) +
                                      (3 * u * t * t * bx) + (t * t * t * cx),
                                  (u * u * u * y) + (3 * u * u * t * ay) +
                                      (3 * u * t * t * by) + (t * t * t * cy));
        }
        std::tie(x, y) = at(2);
        i += 6;
        break;
      }
      case Verb::kClose:
        break;
    }
  }
  return out;
}

/// Whether (x, y) lies inside the polylines `outline` (even-odd) or within
/// `tolerance` units of them.
bool Inside(const std::vector<Polyline>& outline, double x, double y,
            double tolerance) {
  bool in = false;
  double nearest = 1e18;
  for (const Polyline& ring : outline) {
    for (std::size_t k = 0; k < ring.size(); ++k) {
      const auto [x0, y0] = ring[k];
      const auto [x1, y1] = ring[(k + 1) % ring.size()];
      if ((y0 > y) != (y1 > y) && x < x0 + ((y - y0) * (x1 - x0) / (y1 - y0))) {
        in = !in;
      }
      const double dx = x1 - x0;
      const double dy = y1 - y0;
      const double len = (dx * dx) + (dy * dy);
      const double t =
          len == 0
              ? 0
              : std::clamp((((x - x0) * dx) + ((y - y0) * dy)) / len, 0.0, 1.0);
      nearest = std::min(nearest,
                         std::hypot(x - (x0 + (t * dx)), y - (y0 + (t * dy))));
    }
  }
  return in || nearest <= tolerance;
}

SilhouetteSpec Outline(SilhouetteKind kind, int32_t param,
                       const std::string& points = "") {
  return {.kind = kind,
          .param = param,
          .points = points.empty() ? std::vector<int32_t>{}
                                   : test::OutlinePoints(points),
          .fit = SilhouetteFit::kSymbol,
          .placement = points == "rabbit" ? SilhouettePlacement::kWidest
                                          : SilhouettePlacement::kCentre};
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

TEST(Rings, DashesStayInsideTheOutlineAndTheCanvas) {
  const encoder::QrCode code = Code();
  const std::vector<SilhouetteSpec> outlines = {
      Outline(SilhouetteKind::kCircle, 0),
      Outline(SilhouetteKind::kRoundedSquare, 500),
      Outline(SilhouetteKind::kSquircle, 4),
      Outline(SilhouetteKind::kSquircle, 6),
      Outline(SilhouetteKind::kPolygon, 0, "hexagon"),
      Outline(SilhouetteKind::kPolygon, 0, "heart"),
      Outline(SilhouetteKind::kPolygon, 0, "star"),
      Outline(SilhouetteKind::kPolygon, 0, "shield"),
      Outline(SilhouetteKind::kPolygon, 0, "speech-bubble"),
      Outline(SilhouetteKind::kPolygon, 0, "rabbit"),
  };
  for (SilhouetteSpec outline : outlines) {
    for (const SilhouetteFit fit :
         {SilhouetteFit::kSymbol, SilhouetteFit::kQuietZone,
          SilhouetteFit::kSeamless}) {
      for (const int32_t band : {0, 3, 8}) {
        for (const int32_t scale : {kUnit, (kUnit * 6) / 10}) {
          outline.fit = fit;
          GeometryOptions o = Rings(outline, band);
          o.data.scale = scale;
          Geometry g;
          ASSERT_TRUE(BuildGeometry(code, o, g));
          const Layer* edge = Find(g, LayerRole::kDecorationEdge);
          ASSERT_NE(edge, nullptr);
          const std::vector<Polyline> shape = Flatten(g.outline);
          int outside = 0;
          double worst = 0;
          for (const Polyline& dash : Flatten(edge->path)) {
            for (const auto& [x, y] : dash) {
              worst = std::max({worst, -x, -y, x - g.width, y - g.height});
              outside += Inside(shape, x, y, 2.0) ? 0 : 1;
            }
          }
          EXPECT_EQ(outside, 0)
              << "kind " << static_cast<int>(outline.kind) << " param "
              << outline.param << " fit " << static_cast<int>(fit) << " band "
              << band << " scale " << scale;
          EXPECT_LE(worst, 0.0);
        }
      }
    }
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
