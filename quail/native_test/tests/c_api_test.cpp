/* SPDX-License-Identifier: Apache-2.0 */
#include <gtest/gtest.h>

#include <array>
#include <cstdint>
#include <cstring>
#include <string>
#include <vector>

#include "encoder/encoder.h"
#include "export/svg_writer.h"
#include "geometry/builder.h"
#include "geometry/path_ir.h"
#include "quail.h"
#include "test_support.h"

namespace {

struct Symbol {
  int32_t version = 0;
  std::vector<uint8_t> modules;
};

Symbol Encode(const std::string& text) {
  qr_encode_options o{};
  o.struct_size = sizeof(o);
  o.ecc = 1;
  o.min_version = 1;
  o.max_version = 40;
  o.mask = -1;
  o.boost_ecc = 1;
  qr_encode_info info{};
  info.struct_size = sizeof(info);
  std::vector<uint8_t> modules(177 * 177);
  EXPECT_EQ(qr_encode(reinterpret_cast<const uint8_t*>(text.data()),
                      static_cast<int32_t>(text.size()), &o, modules.data(),
                      static_cast<int32_t>(modules.size()), &info),
            QR_OK);
  modules.resize(static_cast<std::size_t>(info.size * info.size));
  return {info.version, modules};
}

qr_geometry_options Geometry() {
  qr_geometry_options o{};
  o.struct_size = sizeof(o);
  o.quiet_zone = 4;
  o.data = {.shape = 5, .scale = 1024, .radius = 512};
  o.timing_as_data = 1;
  o.timing = o.data;
  o.finder_frame = {.shape = 1, .radii = {2048, 0, 2048, 0}, .mirror = 1};
  o.finder_ball = {.shape = 2, .radii = {0, 0, 0, 0}, .mirror = 1};
  o.alignment_frame = {.shape = 0, .radii = {0, 0, 0, 0}, .mirror = 0};
  o.alignment_ball = o.alignment_frame;
  return o;
}

qr_export_options Export() {
  qr_export_options o{};
  o.struct_size = sizeof(o);
  for (auto& f : o.fills) {
    f = {.r = 0, .g = 0, .b = 0, .a = 255};
  }
  o.background = {.r = 255, .g = 255, .b = 255, .a = 255};
  o.module_points = 8;
  return o;
}

std::string Text(const qr_buffer* b) {
  return {reinterpret_cast<const char*>(qr_buffer_data(b)),
          static_cast<std::size_t>(qr_buffer_size(b))};
}

TEST(CApi, StatusMessagesAndNullBuffers) {
  for (int32_t s = 0; s <= QR_ERR_FORMAT_NOT_COMPILED; ++s) {
    EXPECT_NE(std::string(qr_status_message(s)), "unknown status");
  }
  EXPECT_STREQ(qr_status_message(-1), "unknown status");
  EXPECT_STREQ(qr_status_message(99), "unknown status");
  EXPECT_EQ(qr_buffer_data(nullptr), nullptr);
  EXPECT_EQ(qr_buffer_size(nullptr), 0);
  qr_buffer_free(nullptr);
  EXPECT_EQ(qr_abi_version(), 15U);
}

TEST(CApi, PipelineMatchesTheCoreByteForByte) {
  const Symbol s = Encode("https://example.com/c-api");
  const qr_geometry_options g = Geometry();
  qr_buffer* ir = nullptr;
  ASSERT_EQ(qr_geometry_build(s.version, s.modules.data(),
                              static_cast<int32_t>(s.modules.size()), &g, &ir),
            QR_OK);
  quail::geometry::Geometry parsed;
  ASSERT_TRUE(quail::geometry::ParseIr(
      std::span<const uint8_t>(qr_buffer_data(ir),
                               static_cast<std::size_t>(qr_buffer_size(ir))),
      parsed));
  EXPECT_EQ(reinterpret_cast<uintptr_t>(qr_buffer_data(ir)) % 8, 0U);
  qr_export_options e = Export();
  const std::string title = "caf\xC3\xA9";
  e.title = title.data();
  e.title_length = static_cast<int32_t>(title.size());
  qr_buffer* svg = nullptr;
  ASSERT_EQ(qr_export_svg(qr_buffer_data(ir), qr_buffer_size(ir), &e, &svg),
            QR_OK);
  quail::exporter::SvgOptions direct;
  direct.title = title;
  EXPECT_EQ(Text(svg), quail::exporter::ExportSvg(parsed, direct));
  qr_buffer* pdf = nullptr;
  ASSERT_EQ(qr_export_pdf(qr_buffer_data(ir), qr_buffer_size(ir), &e, &pdf),
            QR_OK);
  EXPECT_EQ(Text(pdf).rfind("%PDF-1.4", 0), 0U);
  int32_t w = 0;
  int32_t h = 0;
  qr_buffer* gray = nullptr;
  ASSERT_EQ(
      qr_rasterize(qr_buffer_data(ir), qr_buffer_size(ir), 4, &w, &h, &gray),
      QR_OK);
  EXPECT_EQ(qr_buffer_size(gray), static_cast<int64_t>(w) * h);
  const quail::raster::Raster image{
      .width = w,
      .height = h,
      .gray = {qr_buffer_data(gray),
               qr_buffer_data(gray) + qr_buffer_size(gray)}};
  const auto decoded = quail::test::DecodeRaster(image);
  ASSERT_TRUE(decoded.ok);
  EXPECT_EQ(decoded.bytes, quail::test::Bytes("https://example.com/c-api"));
  qr_buffer* roles = nullptr;
  ASSERT_EQ(qr_roles(s.version, &roles), QR_OK);
  EXPECT_EQ(qr_buffer_size(roles), static_cast<int64_t>(s.modules.size() * 6));
  for (qr_buffer* b : {ir, svg, pdf, gray, roles}) {
    qr_buffer_free(b);
  }
}

TEST(CApi, RejectsMisuseWithoutCrashing) {
  const Symbol s = Encode("misuse");
  const auto n = static_cast<int32_t>(s.modules.size());
  qr_geometry_options g = Geometry();
  qr_buffer* out = nullptr;
  EXPECT_EQ(qr_geometry_build(s.version, nullptr, n, &g, &out),
            QR_ERR_INVALID_ARGUMENT);
  EXPECT_EQ(qr_geometry_build(s.version, s.modules.data(), n - 1, &g, &out),
            QR_ERR_INVALID_ARGUMENT);
  EXPECT_EQ(qr_geometry_build(0, s.modules.data(), n, &g, &out),
            QR_ERR_INVALID_ARGUMENT);
  EXPECT_EQ(qr_geometry_build(41, s.modules.data(), n, &g, &out),
            QR_ERR_INVALID_ARGUMENT);
  EXPECT_EQ(qr_geometry_build(s.version, s.modules.data(), n, nullptr, &out),
            QR_ERR_INVALID_ARGUMENT);
  EXPECT_EQ(qr_geometry_build(s.version, s.modules.data(), n, &g, nullptr),
            QR_ERR_INVALID_ARGUMENT);
  for (const auto mutate : std::vector<void (*)(qr_geometry_options&)>{
           [](qr_geometry_options& o) { o.struct_size = 4; },
           [](qr_geometry_options& o) { o.data.shape = 10; },
           [](qr_geometry_options& o) { o.silhouette_placement = 2; },
           [](qr_geometry_options& o) { o.decoration_pattern = 2; },
           [](qr_geometry_options& o) { o.ring_band = 33; },
           [](qr_geometry_options& o) { o.palette_size = 17; },
           [](qr_geometry_options& o) { o.palette_size = -1; },
           [](qr_geometry_options& o) { o.pattern_style = 8; },
           [](qr_geometry_options& o) {
             o.pattern_style = 1;
             o.pattern_pitch = 100;
           },
           [](qr_geometry_options& o) { o.pattern_finders = 2; },
           [](qr_geometry_options& o) { o.data.shape = -1; },
           [](qr_geometry_options& o) { o.finder_frame.shape = 3; },
           [](qr_geometry_options& o) { o.finder_ball.mirror = 2; },
           [](qr_geometry_options& o) { o.timing_as_data = 7; },
           [](qr_geometry_options& o) { o.silhouette = 5; },
           [](qr_geometry_options& o) { o.silhouette_fit = 3; },
           [](qr_geometry_options& o) {
             o.silhouette = 2;
             o.silhouette_param = 1001;
           },
           [](qr_geometry_options& o) {
             o.silhouette = 3;
             o.silhouette_param = 5;
           },
           [](qr_geometry_options& o) { o.outer_padding = 17; },
           [](qr_geometry_options& o) {
             o.silhouette = 4;
             o.silhouette_point_count = 3;
           },
           [](qr_geometry_options& o) {
             static const std::array<int32_t, 6> kCorner = {0, 0, 9, 0, 0, 9};
             o.silhouette = 4;
             o.silhouette_points = kCorner.data();
             o.silhouette_point_count = 513;
           },
           [](qr_geometry_options& o) {
             static const std::array<int32_t, 6> kCorner = {0, 0, 9, 0, 0, 9};
             o.silhouette = 4;
             o.silhouette_points = kCorner.data();
             o.silhouette_point_count = 3;
           },
           [](qr_geometry_options& o) {
             static const std::array<int32_t, 6> kWide = {0, 0, 70000,
                                                          0, 0, 65536};
             o.silhouette = 4;
             o.silhouette_points = kWide.data();
             o.silhouette_point_count = 3;
           },
           [](qr_geometry_options& o) { o.quiet_zone = 65; },
           [](qr_geometry_options& o) { o.data.radius = 513; }}) {
    qr_geometry_options bad = Geometry();
    mutate(bad);
    EXPECT_EQ(qr_geometry_build(s.version, s.modules.data(), n, &bad, &out),
              QR_ERR_INVALID_ARGUMENT);
  }
  EXPECT_EQ(out, nullptr);
  const std::vector<uint8_t> garbage(64, 0x51);
  qr_export_options e = Export();
  EXPECT_EQ(qr_export_svg(garbage.data(), 64, &e, &out),
            QR_ERR_INVALID_ARGUMENT);
  EXPECT_EQ(qr_export_svg(nullptr, 10, &e, &out), QR_ERR_INVALID_ARGUMENT);
  EXPECT_EQ(qr_export_svg(garbage.data(), -1, &e, &out),
            QR_ERR_INVALID_ARGUMENT);
  EXPECT_EQ(qr_export_pdf(garbage.data(), 64, &e, &out),
            QR_ERR_INVALID_ARGUMENT);
  int32_t w = 0;
  int32_t h = 0;
  EXPECT_EQ(qr_rasterize(garbage.data(), 64, 4, &w, &h, &out),
            QR_ERR_INVALID_ARGUMENT);
  EXPECT_EQ(qr_roles(0, &out), QR_ERR_INVALID_ARGUMENT);
  EXPECT_EQ(qr_roles(1, nullptr), QR_ERR_INVALID_ARGUMENT);
  qr_buffer* ir = nullptr;
  ASSERT_EQ(qr_geometry_build(s.version, s.modules.data(), n, &g, &ir), QR_OK);
  e.title_length = 5;
  EXPECT_EQ(qr_export_svg(qr_buffer_data(ir), qr_buffer_size(ir), &e, &out),
            QR_ERR_INVALID_ARGUMENT);
  e = Export();
  e.title = "x";
  e.title_length = 4097;
  EXPECT_EQ(qr_export_svg(qr_buffer_data(ir), qr_buffer_size(ir), &e, &out),
            QR_ERR_INVALID_ARGUMENT);
  e = Export();
  e.background_shape = 2;
  EXPECT_EQ(qr_export_svg(qr_buffer_data(ir), qr_buffer_size(ir), &e, &out),
            QR_ERR_INVALID_ARGUMENT);
  e = Export();
  e.palette_length = 1;
  EXPECT_EQ(qr_export_svg(qr_buffer_data(ir), qr_buffer_size(ir), &e, &out),
            QR_ERR_INVALID_ARGUMENT);
  const std::array<qr_rgba, 17> colours{};
  e.palette = colours.data();
  e.palette_length = 17;
  EXPECT_EQ(qr_export_pdf(qr_buffer_data(ir), qr_buffer_size(ir), &e, &out),
            QR_ERR_INVALID_ARGUMENT);
  e = Export();
  e.module_points = 0;
  EXPECT_EQ(qr_export_pdf(qr_buffer_data(ir), qr_buffer_size(ir), &e, &out),
            QR_ERR_INVALID_ARGUMENT);
  e = Export();
  e.struct_size = 8;
  EXPECT_EQ(qr_export_svg(qr_buffer_data(ir), qr_buffer_size(ir), &e, &out),
            QR_ERR_INVALID_ARGUMENT);
  EXPECT_EQ(
      qr_rasterize(qr_buffer_data(ir), qr_buffer_size(ir), 65, &w, &h, &out),
      QR_ERR_INVALID_ARGUMENT);
  EXPECT_EQ(qr_rasterize(qr_buffer_data(ir), qr_buffer_size(ir), 4, nullptr, &h,
                         &out),
            QR_ERR_INVALID_ARGUMENT);
  EXPECT_EQ(out, nullptr);
  qr_buffer_free(ir);
}

TEST(CApi, RepeatedUseHoldsNoMemory) {
  const Symbol s = Encode("leak check");
  const qr_geometry_options g = Geometry();
  const qr_export_options e = Export();
  for (int i = 0; i < 200; ++i) {
    qr_buffer* ir = nullptr;
    ASSERT_EQ(
        qr_geometry_build(s.version, s.modules.data(),
                          static_cast<int32_t>(s.modules.size()), &g, &ir),
        QR_OK);
    qr_buffer* svg = nullptr;
    qr_buffer* pdf = nullptr;
    ASSERT_EQ(qr_export_svg(qr_buffer_data(ir), qr_buffer_size(ir), &e, &svg),
              QR_OK);
    ASSERT_EQ(qr_export_pdf(qr_buffer_data(ir), qr_buffer_size(ir), &e, &pdf),
              QR_OK);
    qr_buffer_free(svg);
    qr_buffer_free(pdf);
    qr_buffer_free(ir);
  }
}

}
