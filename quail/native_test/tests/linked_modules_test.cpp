/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/linked_modules.h"

#include <gtest/gtest.h>

#include <array>
#include <cstdint>
#include <vector>

#include "encoder/encoder.h"
#include "export/pdf_writer.h"
#include "export/svg_writer.h"
#include "geometry/builder.h"
#include "geometry/path_ir.h"
#include "raster/rasterizer.h"
#include "test_support.h"

namespace quail::geometry {
namespace {

encoder::QrCode Code() {
  encoder::EncodeOptions o;
  o.min_version = 4;
  return encoder::EncodeText(test::Bytes("bars and chains"), o).value();
}

const Layer* DataLayer(const Geometry& g) {
  for (const Layer& l : g.layers) {
    if (l.role == LayerRole::kData) {
      return &l;
    }
  }
  return nullptr;
}

TEST(LinkedModules, BarsMergeRunsIntoOneSubpath) {
  const std::vector<uint8_t> mask = {1, 1, 1, 0, 1, 0, 0, 0, 0};
  Path h;
  AddBars(h, mask, 3,
          {.shape = ModuleShape::kBarsHorizontal,
           .scale = kUnit,
           .radius = kUnit / 2},
          true);
  EXPECT_EQ(h.groups().size(), 2U);
  Path v;
  AddBars(v, mask, 3,
          {.shape = ModuleShape::kBarsVertical,
           .scale = kUnit,
           .radius = kUnit / 2},
          false);
  EXPECT_EQ(v.groups().size(), 3U);
}

TEST(LinkedModules, ChainsLinkDiagonalAndOptionallyOrthogonalNeighbours) {
  const std::vector<uint8_t> mask = {1, 0, 0, 1, 1, 0, 0, 0, 0};
  const ModuleStyle style{
      .shape = ModuleShape::kChain, .scale = kUnit / 2, .radius = 0};
  Path diagonal;
  AddChain(diagonal, mask, 3, style, false);
  EXPECT_EQ(diagonal.groups().size(), 4U);
  Path full;
  AddChain(full, mask, 3, style, true);
  EXPECT_EQ(full.groups().size(), 6U);
}

TEST(LinkedModules, ChainLayersAreNonZeroAndSurviveEveryWriter) {
  for (const auto shape :
       {ModuleShape::kBarsHorizontal, ModuleShape::kBarsVertical,
        ModuleShape::kChain, ModuleShape::kChainFull}) {
    GeometryOptions o;
    o.data = {.shape = shape, .scale = (kUnit * 7) / 10, .radius = kUnit / 3};
    Geometry g;
    ASSERT_TRUE(BuildGeometry(Code(), o, g));
    const Layer* data = DataLayer(g);
    ASSERT_NE(data, nullptr);
    const bool chain =
        shape == ModuleShape::kChain || shape == ModuleShape::kChainFull;
    EXPECT_EQ(data->nonzero, chain);
    Geometry back;
    ASSERT_TRUE(ParseIr(SerializeIr(g), back));
    EXPECT_EQ(DataLayer(back)->nonzero, chain);
    const std::string svg = exporter::ExportSvg(g, exporter::SvgOptions{});
    EXPECT_EQ(svg.find("fill-rule=\"nonzero\"") != std::string::npos, chain);
    const auto decoded = test::DecodeRaster(raster::Rasterize(g, 4));
    EXPECT_TRUE(decoded.ok) << static_cast<int>(shape);
  }
}

}
}
