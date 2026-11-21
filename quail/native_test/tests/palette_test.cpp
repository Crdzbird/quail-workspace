/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/palette.h"

#include <gtest/gtest.h>

#include <cstddef>
#include <cstdint>
#include <set>
#include <string>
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
  encoder::EncodeOptions options;
  options.min_version = 4;
  return encoder::EncodeText(test::Bytes("https://example.com/palette"),
                             options)
      .value();
}

GeometryOptions Dots(int32_t palette, uint32_t seed = 0) {
  GeometryOptions o;
  o.data = {
      .shape = ModuleShape::kCircle, .scale = (kUnit * 85) / 100, .radius = 0};
  o.silhouette = {.kind = SilhouetteKind::kCircle,
                  .param = 0,
                  .points = {},
                  .fit = SilhouetteFit::kSeamless};
  o.palette_size = palette;
  o.palette_seed = seed;
  return o;
}

Geometry Build(const GeometryOptions& o) {
  Geometry g;
  EXPECT_TRUE(BuildGeometry(Code(), o, g));
  return g;
}

TEST(Palette, DataAndDecorationSubpathsGetSlotsInRange) {
  const Geometry g = Build(Dots(5));
  std::set<uint16_t> seen;
  for (const Layer& l : g.layers) {
    const bool coloured = l.role == LayerRole::kData ||
                          l.role == LayerRole::kDecoration ||
                          l.role == LayerRole::kDecorationEdge;
    EXPECT_EQ(l.palette, coloured);
    if (coloured) {
      for (const uint16_t slot : l.path.groups()) {
        EXPECT_LT(slot, 5);
        seen.insert(slot);
      }
    }
  }
  EXPECT_EQ(seen.size(), 5U);
  EXPECT_FALSE(Build(Dots(0)).layers.front().palette);
}

TEST(Palette, SlotsFollowTheSeedButNotTheRaster) {
  const Geometry a = Build(Dots(4, 1));
  const Geometry b = Build(Dots(4, 2));
  EXPECT_EQ(SerializeIr(a), SerializeIr(Build(Dots(4, 1))));
  EXPECT_NE(SerializeIr(a), SerializeIr(b));
  EXPECT_EQ(raster::Rasterize(a, 4).gray,
            raster::Rasterize(Build(Dots(0)), 4).gray);
}

TEST(Palette, SplittingByGroupKeepsEveryVerb) {
  const Geometry g = Build(Dots(3));
  for (const Layer& l : g.layers) {
    if (!l.palette) {
      continue;
    }
    std::size_t verbs = 0;
    std::size_t subpaths = 0;
    const std::vector<Path> slots = SplitByGroup(l.path);
    for (std::size_t s = 0; s < slots.size(); ++s) {
      verbs += slots[s].verbs().size();
      subpaths += slots[s].groups().size();
      for (const uint16_t group : slots[s].groups()) {
        EXPECT_EQ(group, s);
      }
    }
    EXPECT_EQ(verbs, l.path.verbs().size());
    EXPECT_EQ(subpaths, l.path.groups().size());
  }
}

TEST(Palette, TheIrKeepsTheFlagAndExportsColourEachSlot) {
  const Geometry g = Build(Dots(3));
  const std::vector<uint8_t> ir = SerializeIr(g);
  Geometry back;
  ASSERT_TRUE(ParseIr(ir, back));
  for (std::size_t i = 0; i < g.layers.size(); ++i) {
    EXPECT_EQ(back.layers[i].palette, g.layers[i].palette);
  }
  std::vector<uint8_t> bad = ir;
  bad.at(32 + 2) = 4;
  EXPECT_FALSE(ParseIr(bad, back));
  exporter::SvgOptions svg;
  svg.style.palette = {{.r = 0xF5, .g = 0xC5, .b = 0x18, .a = 255},
                       {.r = 0xE6, .g = 0x7E, .b = 0x22, .a = 255},
                       {.r = 0xC0, .g = 0x39, .b = 0x2B, .a = 255}};
  const std::string out = exporter::ExportSvg(g, svg);
  for (const char* hex : {"#f5c518", "#e67e22", "#c0392b"}) {
    EXPECT_NE(out.find(hex), std::string::npos) << hex;
  }
  const std::string plain = exporter::ExportSvg(g, exporter::SvgOptions{});
  EXPECT_EQ(plain.find("#f5c518"), std::string::npos);
  exporter::PdfOptions pdf;
  pdf.style.palette = svg.style.palette;
  const auto doc = exporter::ExportPdf(g, pdf);
  EXPECT_NE(doc, exporter::ExportPdf(g, exporter::PdfOptions{}));
}

}
}
