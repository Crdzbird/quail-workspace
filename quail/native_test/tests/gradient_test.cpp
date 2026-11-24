/* SPDX-License-Identifier: Apache-2.0 */
#include <gtest/gtest.h>

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "encoder/encoder.h"
#include "export/pdf_writer.h"
#include "export/svg_writer.h"
#include "geometry/builder.h"
#include "geometry/path_ir.h"
#include "quail.h"
#include "test_support.h"

namespace quail::exporter {
namespace {

constexpr Rgba kTeal{.r = 0x0E, .g = 0x7C, .b = 0x86, .a = 255};
constexpr Rgba kIndigo{.r = 0x3A, .g = 0x1C, .b = 0x9E, .a = 255};
constexpr Rgba kRed{.r = 0xC0, .g = 0x39, .b = 0x2B, .a = 255};

geometry::Geometry Sample() {
  const auto code = encoder::EncodeText(
      test::Bytes("https://example.com/gradient"), encoder::EncodeOptions{});
  geometry::GeometryOptions options;
  options.silhouette.kind = geometry::SilhouetteKind::kCircle;
  options.silhouette.fit = geometry::SilhouetteFit::kSeamless;
  geometry::Geometry g;
  EXPECT_TRUE(geometry::BuildGeometry(code.value(), options, g));
  return g;
}

uint32_t Bit(geometry::LayerRole role) {
  return 1U << static_cast<uint32_t>(role);
}

ExportStyle Gradient(int32_t angle) {
  ExportStyle style;
  style.gradient.roles =
      Bit(geometry::LayerRole::kData) | Bit(geometry::LayerRole::kDecoration);
  style.gradient.angle = angle;
  style.gradient.colors = {kTeal, kIndigo};
  style.fills[static_cast<std::size_t>(geometry::LayerRole::kFinderFrame)] =
      kRed;
  return style;
}

std::size_t Count(const std::string& text, const std::string& part) {
  std::size_t n = 0;
  for (std::size_t at = text.find(part); at != std::string::npos;
       at = text.find(part, at + 1)) {
    ++n;
  }
  return n;
}

TEST(Gradient, SvgFillsTheChosenLayersWithALinearGradient) {
  const geometry::Geometry g = Sample();
  SvgOptions svg;
  svg.style = Gradient(0);
  const std::string out = ExportSvg(g, svg);
  EXPECT_EQ(Count(out, "<linearGradient "), 1U);
  EXPECT_NE(out.find("gradientUnits=\"userSpaceOnUse\""), std::string::npos);
  EXPECT_NE(out.find("x1=\"0\" y1=\"" + std::to_string(g.height / 2) +
                     "\" x2=\"" + std::to_string(g.width) + "\" y2=\"" +
                     std::to_string(g.height / 2) + "\""),
            std::string::npos);
  EXPECT_NE(out.find("<stop offset=\"0\" stop-color=\"#0e7c86\"/>"),
            std::string::npos);
  EXPECT_NE(out.find("<stop offset=\"1\" stop-color=\"#3a1c9e\"/>"),
            std::string::npos);
  EXPECT_EQ(Count(out, "fill=\"url(#quail-gradient-"), 2U);
  EXPECT_NE(out.find("fill=\"#c0392b\""), std::string::npos);
  EXPECT_EQ(out.find("fill=\"#0e7c86\""), std::string::npos);
}

TEST(Gradient, AngleStopsAndAlphaFollowTheStyle) {
  const geometry::Geometry g = Sample();
  SvgOptions svg;
  svg.style = Gradient(16384);
  svg.style.gradient.colors = {
      kTeal, {.r = 0, .g = 0, .b = 0, .a = 128}, kIndigo};
  svg.style.gradient.stops = {0, 16384, 65536};
  const std::string out = ExportSvg(g, svg);
  EXPECT_NE(out.find("x1=\"" + std::to_string(g.width / 2) +
                     "\" y1=\"0\" x2=\"" + std::to_string(g.width / 2) +
                     "\" y2=\"" + std::to_string(g.height) + "\""),
            std::string::npos);
  EXPECT_NE(out.find("<stop offset=\"0.25\" stop-color=\"#000000\" "
                     "stop-opacity=\"0.5019\"/>"),
            std::string::npos);
  EXPECT_EQ(ExportSvg(g, svg), out);
}

TEST(Gradient, PlainStylesAndPdfStayAsBefore) {
  const geometry::Geometry g = Sample();
  const std::string plain = ExportSvg(g, SvgOptions{});
  EXPECT_EQ(plain.find("linearGradient"), std::string::npos);
  SvgOptions one;
  one.style = Gradient(0);
  one.style.gradient.colors = {kTeal};
  EXPECT_EQ(ExportSvg(g, one).find("linearGradient"), std::string::npos);
  PdfOptions pdf;
  pdf.style = Gradient(0);
  PdfOptions first;
  first.style = pdf.style;
  first.style.gradient = {};
  for (const auto role :
       {geometry::LayerRole::kData, geometry::LayerRole::kDecoration}) {
    first.style.fills.at(static_cast<std::size_t>(role)) = kTeal;
  }
  EXPECT_EQ(ExportPdf(g, pdf), ExportPdf(g, first));
}

TEST(Gradient, TheCAbiChecksGradientOptions) {
  const std::vector<uint8_t> ir = geometry::SerializeIr(Sample());
  const std::vector<qr_rgba> colors = {{14, 124, 134, 255}, {58, 28, 158, 255}};
  qr_export_options o{};
  o.struct_size = sizeof o;
  o.module_points = 8;
  o.background = {255, 255, 255, 255};
  o.gradient_roles = 1U;
  o.gradient_colors = colors.data();
  o.gradient_length = 2;
  qr_buffer* out = nullptr;
  ASSERT_EQ(qr_export_svg(ir.data(), static_cast<int64_t>(ir.size()), &o, &out),
            QR_OK);
  const std::string svg(reinterpret_cast<const char*>(qr_buffer_data(out)),
                        static_cast<std::size_t>(qr_buffer_size(out)));
  qr_buffer_free(out);
  EXPECT_NE(svg.find("<linearGradient "), std::string::npos);
  const std::vector<int32_t> backwards = {65536, 0};
  const auto rejects = [&](qr_export_options bad) {
    qr_buffer* none = nullptr;
    EXPECT_EQ(
        qr_export_svg(ir.data(), static_cast<int64_t>(ir.size()), &bad, &none),
        QR_ERR_INVALID_ARGUMENT);
    EXPECT_EQ(none, nullptr);
  };
  qr_export_options bad = o;
  bad.gradient_length = 1;
  rejects(bad);
  bad = o;
  bad.gradient_length = 17;
  rejects(bad);
  bad = o;
  bad.gradient_colors = nullptr;
  rejects(bad);
  bad = o;
  bad.gradient_stops = backwards.data();
  rejects(bad);
  bad = o;
  bad.gradient_roles = 1U << 7U;
  rejects(bad);
}

}
}
