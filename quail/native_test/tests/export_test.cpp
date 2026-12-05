/* SPDX-License-Identifier: Apache-2.0 */
#include <gtest/gtest.h>

#include <array>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <map>
#include <sstream>

#include "encoder/encoder.h"
#include "export/pdf_writer.h"
#include "export/svg_writer.h"
#include "geometry/builder.h"
#include "geometry/path_ir.h"
#include "outlines.h"
#include "raster/rasterizer.h"
#include "style_catalog.h"
#include "test_support.h"

namespace quail::exporter {
namespace {

uint64_t Fnv(const std::string& bytes) {
  uint64_t h = 0xcbf29ce484222325ULL;
  for (const char c : bytes) {
    h = (h ^ static_cast<uint8_t>(c)) * 0x100000001b3ULL;
  }
  return h;
}

std::string Hex(uint64_t v) {
  std::array<char, 17> out{};
  std::snprintf(out.data(), out.size(), "%016llx",
                static_cast<unsigned long long>(v));
  return out.data();
}

geometry::Geometry Sample(const geometry::GeometryOptions& options) {
  const auto code = encoder::EncodeText(
      test::Bytes("https://example.com/geometry"), encoder::EncodeOptions{});
  geometry::Geometry g;
  EXPECT_TRUE(geometry::BuildGeometry(code.value(), options, g));
  return g;
}

TEST(Svg, IsSelfContainedAndAccessible) {
  SvgOptions options;
  options.title = "Link to <example> & \"more\"";
  options.description = "A QR code";
  options.width_px = 320;
  options.style
      .fills[static_cast<std::size_t>(geometry::LayerRole::kFinderFrame)] = {
      200, 0, 0, 255};
  const std::string svg = ExportSvg(Sample({}), options);
  EXPECT_EQ(svg.rfind("<svg xmlns=\"http://www.w3.org/2000/svg\"", 0), 0U);
  EXPECT_NE(svg.find("viewBox=\"0 0 "), std::string::npos);
  EXPECT_NE(
      svg.find("aria-label=\"Link to &lt;example&gt; &amp; &quot;more&quot;\""),
      std::string::npos);
  EXPECT_NE(svg.find("<title>"), std::string::npos);
  EXPECT_NE(svg.find("<desc>A QR code</desc>"), std::string::npos);
  EXPECT_EQ(svg.find("<script"), std::string::npos);
  EXPECT_EQ(svg.find("href"), std::string::npos);
  EXPECT_EQ(svg.find("style"), std::string::npos);
  std::size_t paths = 0;
  for (std::size_t at = svg.find("<path"); at != std::string::npos;
       at = svg.find("<path", at + 1)) {
    ++paths;
  }
  EXPECT_EQ(paths, 3U);
}

TEST(Pdf, CrossReferenceOffsetsPointAtObjects) {
  PdfOptions options;
  options.title = "caf\xC3\xA9 \xF0\x9F\x90\xA6";
  const auto bytes = ExportPdf(Sample({}), options);
  const std::string pdf(bytes.begin(), bytes.end());
  ASSERT_EQ(pdf.rfind("%PDF-1.4\n", 0), 0U);
  const std::size_t startxref = pdf.rfind("startxref\n");
  const std::size_t xref = std::stoul(pdf.substr(startxref + 10));
  ASSERT_EQ(pdf.compare(xref, 5, "xref\n"), 0);
  std::istringstream table(pdf.substr(xref + 5));
  int first = 0;
  int count = 0;
  table >> first >> count;
  ASSERT_EQ(count, 6);
  for (int i = 0; i < count; ++i) {
    std::string offset;
    std::string generation;
    std::string kind;
    table >> offset >> generation >> kind;
    if (i == 0) {
      continue;
    }
    EXPECT_EQ(
        pdf.compare(std::stoul(offset), 8, std::to_string(i) + " 0 obj\n"), 0);
  }
  EXPECT_NE(pdf.find("/Title <FEFF00630061006600E90020D83DDC26>"),
            std::string::npos);
  const std::size_t length_at = pdf.find("/Length ");
  const std::size_t length = std::stoul(pdf.substr(length_at + 8));
  const std::size_t stream = pdf.find("stream\n", length_at) + 7;
  EXPECT_EQ(pdf.compare(stream + length, 9, "endstream"), 0);
  EXPECT_TRUE(
      ExportPdf(Sample({}),
                PdfOptions{.style = {}, .module_points = 0, .title = ""})
          .empty());
}

TEST(Export, QuadraticCurvesAndAlphaFromParsedGeometry) {
  using geometry::Verb;
  const auto v = [](Verb verb) { return static_cast<uint8_t>(verb); };
  geometry::Geometry g{.width = 4096, .height = 4096, .layers = {}};
  g.layers.push_back(
      {.role = geometry::LayerRole::kData,
       .path = geometry::Path::FromParts(
           {v(Verb::kMove), v(Verb::kQuad), v(Verb::kLine), v(Verb::kClose)},
           {0, 0, 2048, 4096, 4096, 0, 0, -2048}, {0})});
  SvgOptions svg;
  svg.style.fills[0] = {.r = 10, .g = 20, .b = 30, .a = 128};
  svg.style.background.a = 0;
  const std::string out = ExportSvg(g, svg);
  EXPECT_NE(out.find("q2048 4096 4096 0"), std::string::npos);
  EXPECT_NE(out.find("fill-opacity=\"0.5019\""), std::string::npos);
  EXPECT_NE(out.find("l-4096-2048"), std::string::npos);
  EXPECT_EQ(out.find("#ffffff"), std::string::npos);
  PdfOptions pdf;
  pdf.style = svg.style;
  const auto bytes = ExportPdf(g, pdf);
  const std::string text(bytes.begin(), bytes.end());
  EXPECT_NE(text.find("1365 2730 2731 2730 4096 0 c"), std::string::npos);
  EXPECT_NE(text.find("0.0392 0.0784 0.1176 rg"), std::string::npos);
  EXPECT_EQ(FormatDecimal(-1500, 3), "-1.5");
  EXPECT_EQ(FormatDecimal(2000, 3), "2");
}

TEST(Golden, GeometrySvgPdfAndRasterHashes) {
  const std::string path = std::string(QUAIL_GOLDEN_DIR) + "/geometry.txt";
  std::ostringstream actual;
  auto styles = test::StyleCatalog();
  for (auto& extra : test::SilhouetteCatalog()) {
    styles.push_back(std::move(extra));
  }
  for (const char* name : {"heart", "circle"}) {
    geometry::GeometryOptions o;
    o.silhouette = {
        .kind = std::string(name) == "circle"
                    ? geometry::SilhouetteKind::kCircle
                    : geometry::SilhouetteKind::kPolygon,
        .param = 0,
        .points = std::string(name) == "circle" ? std::vector<int32_t>{}
                                                : test::OutlinePoints(name),
        .fit = geometry::SilhouetteFit::kSeamless,
    };
    styles.push_back({std::string("outline-") + name + "-seamless", o});
  }
  geometry::GeometryOptions rabbit;
  rabbit.silhouette = {.kind = geometry::SilhouetteKind::kPolygon,
                       .param = 0,
                       .points = test::OutlinePoints("rabbit"),
                       .fit = geometry::SilhouetteFit::kSeamless,
                       .placement = geometry::SilhouettePlacement::kWidest};
  styles.push_back({"figure-rabbit-seamless-widest", rabbit});
  for (const auto& [name, shape] :
       {std::pair{"bars-horizontal", geometry::ModuleShape::kBarsHorizontal},
        std::pair{"bars-vertical", geometry::ModuleShape::kBarsVertical},
        std::pair{"chain", geometry::ModuleShape::kChain},
        std::pair{"chain-full", geometry::ModuleShape::kChainFull}}) {
    geometry::GeometryOptions o;
    o.data = {.shape = shape,
              .scale = (geometry::kUnit * 3) / 4,
              .radius = geometry::kUnit / 4};
    styles.push_back({name, o});
  }
  for (const std::string name : {"circle", "heart", "rabbit"}) {
    geometry::GeometryOptions o;
    o.silhouette = {
        .kind = name == "circle" ? geometry::SilhouetteKind::kCircle
                                 : geometry::SilhouetteKind::kPolygon,
        .param = 0,
        .points = name == "circle" ? std::vector<int32_t>{}
                                   : test::OutlinePoints(name),
        .fit = geometry::SilhouetteFit::kSeamless,
        .placement = name == "rabbit" ? geometry::SilhouettePlacement::kWidest
                                      : geometry::SilhouettePlacement::kCentre,
    };
    o.decoration_pattern = geometry::DecorationPattern::kRings;
    o.ring_band = 4;
    o.data = {.shape = geometry::ModuleShape::kBarsHorizontal,
              .scale = (geometry::kUnit * 3) / 4,
              .radius = geometry::kUnit / 4};
    styles.push_back({"rings-" + name, o});
  }
  geometry::GeometryOptions palette;
  palette.data = {.shape = geometry::ModuleShape::kCircle,
                  .scale = (geometry::kUnit * 3) / 4,
                  .radius = geometry::kUnit / 4};
  palette.palette_size = 4;
  palette.palette_seed = 3;
  styles.push_back({"palette-dots", palette});
  constexpr std::array<const char*, 7> kPatterns = {
      "spiral",  "concentric", "wave-lines", "rosette",
      "mandala", "op-art",     "halftone",
  };
  for (int32_t s = 1; s <= 7; ++s) {
    geometry::GeometryOptions o;
    o.pattern = {.style = static_cast<geometry::PatternStyle>(s),
                 .pitch = s == 7 ? geometry::kUnit / 2 : geometry::kUnit / 4,
                 .light = 125,
                 .dark = 1000,
                 .patterned_finders = s == 1};
    styles.push_back({std::string("pattern-") +
                          kPatterns.at(static_cast<std::size_t>(s - 1)),
                      o});
  }
  using geometry::EyeShape;
  const auto eyes = [&styles](const char* name, EyeShape frame, EyeShape ball) {
    geometry::GeometryOptions o;
    o.finder_frame.shape = frame;
    o.finder_ball.shape = ball;
    o.alignment_frame.shape = frame;
    o.alignment_ball.shape = ball;
    styles.push_back({name, o});
  };
  eyes("eyes-squircle", EyeShape::kSquircle, EyeShape::kSquircle);
  eyes("eyes-flower", EyeShape::kSquare, EyeShape::kFlower);
  eyes("eyes-petals", EyeShape::kSquare, EyeShape::kPetals);
  eyes("eyes-dotted", EyeShape::kDotted, EyeShape::kCircle);
  geometry::GeometryOptions leaf;
  leaf.finder_frame = {
      .shape = EyeShape::kRounded, .radii = {2560, 0, 2560, 0}, .mirror = true};
  leaf.finder_ball = {
      .shape = EyeShape::kRounded, .radii = {1024, 0, 1024, 0}, .mirror = true};
  styles.push_back({"eyes-leaf", leaf});
  for (const auto& style : styles) {
    const geometry::Geometry g = Sample(style.options);
    const auto ir = geometry::SerializeIr(g);
    const auto pdf = ExportPdf(g, PdfOptions{});
    const auto image = raster::Rasterize(g, 4);
    actual << style.name << " " << Hex(Fnv(std::string(ir.begin(), ir.end())))
           << " " << Hex(Fnv(ExportSvg(g, SvgOptions{}))) << " "
           << Hex(Fnv(std::string(pdf.begin(), pdf.end()))) << " "
           << Hex(Fnv(std::string(image.gray.begin(), image.gray.end())))
           << "\n";
  }
  if (std::getenv("QUAIL_WRITE_GOLDENS") != nullptr) {
    std::ofstream(path) << actual.str();
  }
  std::ifstream file(path);
  ASSERT_TRUE(file.is_open()) << "run once with QUAIL_WRITE_GOLDENS=1";
  std::stringstream expected;
  expected << file.rdbuf();
  EXPECT_EQ(actual.str(), expected.str());
}

}
}
