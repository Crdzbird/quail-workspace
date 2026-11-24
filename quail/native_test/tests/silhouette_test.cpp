/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/silhouette.h"

#include <gtest/gtest.h>

#include <cstddef>
#include <cstdint>
#include <utility>
#include <vector>

#include "encoder/encoder.h"
#include "export/export_style.h"
#include "geometry/builder.h"
#include "geometry/path_ir.h"
#include "outlines.h"
#include "raster/rasterizer.h"
#include "test_support.h"

namespace quail::geometry {
namespace {

encoder::QrCode Code(int version) {
  encoder::EncodeOptions options;
  options.min_version = version;
  return encoder::EncodeText(test::Bytes("silhouette"), options).value();
}

SilhouetteSpec Spec(SilhouetteKind kind, int32_t param = 0,
                    SilhouetteFit fit = SilhouetteFit::kSymbol) {
  return {.kind = kind, .param = param, .points = {}, .fit = fit};
}

SilhouetteSpec Heart() {
  return {.kind = SilhouetteKind::kPolygon,
          .param = 0,
          .points = {32768, 13000, 45000, 0, 65536, 10000, 65536, 30000, 32768,
                     65536, 0, 30000, 0, 10000, 20000, 0},
          .fit = SilhouetteFit::kSymbol};
}

std::vector<SilhouetteSpec> Shapes() {
  return {Spec(SilhouetteKind::kCircle),
          Spec(SilhouetteKind::kCircle, 0, SilhouetteFit::kQuietZone),
          Spec(SilhouetteKind::kRoundedSquare, 400),
          Spec(SilhouetteKind::kSquircle, 4),
          Spec(SilhouetteKind::kSquircle, 8),
          Heart()};
}

int32_t Cells(const Geometry& g) { return g.width / kUnit; }

TEST(Silhouette, QuietZoneFitKeepsTheCircleMarginAndSymbolFitIsTighter) {
  for (int32_t side = 21; side <= 185; side += 4) {
    const int32_t qz = SilhouetteMargin(
        Spec(SilhouetteKind::kCircle, 0, SilhouetteFit::kQuietZone), side,
        side);
    EXPECT_EQ(qz, CircleMargin(side)) << side;
    const int32_t sym =
        SilhouetteMargin(Spec(SilhouetteKind::kCircle), side, side - 6);
    EXPECT_LT(sym, qz) << side;
  }
  EXPECT_EQ(SilhouetteMargin(Spec(SilhouetteKind::kSquare), 29, 21), 0);
}

TEST(Silhouette, DecorationStaysInsideTheOutlineAndOutOfTheQuietZone) {
  const encoder::QrCode code = Code(3);
  for (const SilhouetteSpec& shape : Shapes()) {
    GeometryOptions o;
    o.silhouette = shape;
    o.outer_padding = 2;
    o.data = {.shape = ModuleShape::kCircle, .scale = kUnit / 2, .radius = 0};
    Geometry g;
    ASSERT_TRUE(BuildGeometry(code, o, g));
    ASSERT_FALSE(g.outline.empty());
    const int32_t cells = Cells(g);
    const int32_t span = cells - 4;
    const int32_t side = code.size + 8;
    const int32_t origin = 2 + ((span - side) / 2);
    const Path* decoration = nullptr;
    for (const Layer& l : g.layers) {
      decoration = l.role == LayerRole::kDecoration ? &l.path : decoration;
    }
    if (decoration == nullptr) {
      EXPECT_EQ(span, side);
      continue;
    }
    const auto& p = decoration->points();
    for (std::size_t i = 0; i + 1 < p.size(); i += 2) {
      const int32_t x = p[i] / kUnit;
      const int32_t y = p[i + 1] / kUnit;
      EXPECT_FALSE(x >= origin && y >= origin && x < origin + side &&
                   y < origin + side);
      EXPECT_TRUE(ShapeContains(shape, x - 2, y - 2, span) &&
                  ShapeContains(shape, x - 1, y - 1, span));
    }
  }
}

bool Between(int32_t v, int32_t lo, int32_t hi) { return v >= lo && v <= hi; }

/// The light L outside each finder of a symbol of `size` modules.
bool Guarded(int32_t x, int32_t y, int32_t size) {
  const bool near = Between(x, -1, 7) || Between(x, size - 8, size);
  const bool beside = Between(y, -1, 7) || Between(y, size - 8, size);
  return (y == -1 && near) || (x == -1 && beside) ||
         (x == size && Between(y, -1, 7)) || (y == size && Between(x, -1, 7));
}

TEST(Silhouette, SeamlessDecorationRunsUpToTheSymbolButNotTheEyes) {
  const encoder::QrCode code = Code(3);
  for (SilhouetteSpec shape : Shapes()) {
    shape.fit = SilhouetteFit::kSeamless;
    GeometryOptions o;
    o.silhouette = shape;
    o.data = {.shape = ModuleShape::kCircle, .scale = kUnit / 2, .radius = 0};
    Geometry g;
    ASSERT_TRUE(BuildGeometry(code, o, g));
    const int32_t origin = (Cells(g) - code.size) / 2;
    const Path* decoration = nullptr;
    for (const Layer& l : g.layers) {
      decoration = l.role == LayerRole::kDecorationEdge ? &l.path : decoration;
      EXPECT_NE(l.role, LayerRole::kDecoration);
    }
    ASSERT_NE(decoration, nullptr);
    bool touches = false;
    const auto& p = decoration->points();
    for (std::size_t i = 0; i + 1 < p.size(); i += 2) {
      const int32_t x = (p[i] / kUnit) - origin;
      const int32_t y = (p[i + 1] / kUnit) - origin;
      EXPECT_FALSE(x >= 0 && y >= 0 && x < code.size && y < code.size);
      EXPECT_FALSE(Guarded(x, y, code.size)) << x << "," << y;
      touches = touches || x == -1 || y == -1;
    }
    EXPECT_TRUE(touches);
  }
}

TEST(Silhouette, SeamlessCodesDecode) {
  const encoder::QrCode code = Code(5);
  const std::vector<ModuleStyle> modules = {
      {.shape = ModuleShape::kSquare, .scale = kUnit, .radius = 0},
      {.shape = ModuleShape::kCircle, .scale = (kUnit * 85) / 100, .radius = 0},
      {.shape = ModuleShape::kLiquid, .scale = kUnit, .radius = kUnit / 2}};
  for (SilhouetteSpec shape : Shapes()) {
    shape.fit = SilhouetteFit::kSeamless;
    for (const ModuleStyle& m : modules) {
      GeometryOptions o;
      o.silhouette = shape;
      o.data = m;
      Geometry g;
      ASSERT_TRUE(BuildGeometry(code, o, g));
      const auto decoded = test::DecodeRaster(raster::Rasterize(g, 4));
      EXPECT_TRUE(decoded.ok) << static_cast<int>(shape.kind);
      EXPECT_EQ(decoded.bytes, test::Bytes("silhouette"));
    }
  }
}

TEST(Silhouette, WidestPlacementPutsTheCodeInsideAnyFigure) {
  const encoder::QrCode code = Code(5);
  for (const char* name : {"rabbit", "person", "bottle", "state"}) {
    GeometryOptions o;
    o.silhouette = {.kind = SilhouetteKind::kPolygon,
                    .param = 0,
                    .points = test::OutlinePoints(name),
                    .fit = SilhouetteFit::kSeamless,
                    .placement = SilhouettePlacement::kWidest};
    Geometry placed;
    ASSERT_TRUE(BuildGeometry(code, o, placed)) << name;
    ASSERT_GE(placed.symbol_x, 0);
    const int32_t span = Cells(placed);
    for (int32_t i = -1; i <= code.size + 1; ++i) {
      for (const auto& [x, y] :
           {std::pair{placed.symbol_x + i, placed.symbol_y - 1},
            std::pair{placed.symbol_x + i, placed.symbol_y + code.size + 1},
            std::pair{placed.symbol_x - 1, placed.symbol_y + i},
            std::pair{placed.symbol_x + code.size + 1, placed.symbol_y + i}}) {
        EXPECT_TRUE(ShapeContains(o.silhouette, x, y, span)) << name;
      }
    }
    o.silhouette.placement = SilhouettePlacement::kCentre;
    Geometry centred;
    if (BuildGeometry(code, o, centred)) {
      EXPECT_LE(placed.width, centred.width) << name;
      EXPECT_EQ(centred.symbol_x, -1);
    }
    const auto decoded = test::DecodeRaster(raster::Rasterize(placed, 4));
    EXPECT_TRUE(decoded.ok) << name;
    Geometry back;
    ASSERT_TRUE(ParseIr(SerializeIr(placed), back));
    EXPECT_EQ(back.symbol_x, placed.symbol_x);
    EXPECT_EQ(back.symbol_y, placed.symbol_y);
  }
}

TEST(Silhouette, PolygonTestHoldsOnLargeCanvases) {
  const SilhouetteSpec hexagon{.kind = SilhouetteKind::kPolygon,
                               .param = 0,
                               .points = test::OutlinePoints("hexagon"),
                               .fit = SilhouetteFit::kSymbol};
  for (const int64_t den : {int64_t{69}, int64_t{70656}, int64_t{1} << 24}) {
    const int64_t right = (hexagon.points[2] * den) / kShapeOne;
    EXPECT_TRUE(ShapeContains(hexagon, right - (den / 64), den / 2, den))
        << den;
    EXPECT_FALSE(ShapeContains(hexagon, right + (den / 64), den / 2, den))
        << den;
    EXPECT_FALSE(
        ShapeContains(hexagon, right + (den / 64), (den * 4) / 10, den))
        << den;
    EXPECT_TRUE(ShapeContains(hexagon, den / 2, den / 2, den)) << den;
  }
}

TEST(Silhouette, SquareCodesGetAnOutlineOnlyWithPadding) {
  const encoder::QrCode code = Code(1);
  GeometryOptions o;
  Geometry plain;
  ASSERT_TRUE(BuildGeometry(code, o, plain));
  EXPECT_TRUE(plain.outline.empty());
  o.outer_padding = 3;
  Geometry padded;
  ASSERT_TRUE(BuildGeometry(code, o, padded));
  EXPECT_EQ(padded.width, plain.width + (6 * kUnit));
  ASSERT_FALSE(padded.outline.empty());
  EXPECT_EQ(padded.outline.points()[0], 3 * kUnit);
}

TEST(Silhouette, OutlinesSurviveThePathIr) {
  GeometryOptions o;
  o.silhouette = Heart();
  Geometry g;
  ASSERT_TRUE(BuildGeometry(Code(2), o, g));
  Geometry back;
  ASSERT_TRUE(ParseIr(SerializeIr(g), back));
  EXPECT_EQ(back.layers.size(), g.layers.size());
  EXPECT_EQ(back.outline.points(), g.outline.points());
  Geometry twice = g;
  twice.layers.push_back({.role = LayerRole::kOutline, .path = g.outline});
  EXPECT_FALSE(ParseIr(SerializeIr(twice), back));
}

TEST(Silhouette, RejectsOutlinesThatCannotHoldTheCode) {
  GeometryOptions o;
  o.silhouette = {.kind = SilhouetteKind::kPolygon,
                  .param = 0,
                  .points = {0, 0, 9000, 0, 0, 9000},
                  .fit = SilhouetteFit::kSymbol};
  Geometry g;
  EXPECT_FALSE(BuildGeometry(Code(1), o, g));
  o.silhouette = Spec(SilhouetteKind::kSquircle, 3);
  EXPECT_FALSE(BuildGeometry(Code(1), o, g));
  o.silhouette = Spec(SilhouetteKind::kSquare);
  o.outer_padding = 17;
  EXPECT_FALSE(BuildGeometry(Code(1), o, g));
  EXPECT_FALSE(ShapeContains(Spec(SilhouetteKind::kCircle), -1, 0, 10));
  EXPECT_TRUE(ShapeContains(Spec(SilhouetteKind::kSquare), 5, 5, 10));
  EXPECT_FALSE(
      ShapeContains(Spec(SilhouetteKind::kRoundedSquare, 1000), 0, 0, 10));
}

TEST(Silhouette, ExportBackgroundFollowsTheOutlineWhenAsked) {
  GeometryOptions o;
  o.silhouette = Spec(SilhouetteKind::kCircle);
  Geometry g;
  ASSERT_TRUE(BuildGeometry(Code(1), o, g));
  exporter::ExportStyle style;
  EXPECT_EQ(exporter::BackgroundPath(g, style).points(), g.outline.points());
  style.background_outline = false;
  EXPECT_NE(exporter::BackgroundPath(g, style).points(), g.outline.points());
}

}
}
