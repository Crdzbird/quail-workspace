/* SPDX-License-Identifier: Apache-2.0 */
#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <utility>
#include <vector>

#include "encoder/tables.h"
#include "export/pdf_writer.h"
#include "export/svg_writer.h"
#include "geometry/builder.h"
#include "geometry/path_ir.h"
#include "quail.h"
#include "quail_buffer.h"
#include "raster/rasterizer.h"
#include "roles/roles.h"

namespace {

using quail::c_api::Emit;
using quail::c_api::Guard;
using quail::geometry::EyeShape;
using quail::geometry::ModuleShape;

constexpr int32_t kMaxText = 4096;

bool Flag(int32_t v) { return v == 0 || v == 1; }

bool ToModule(const qr_module_style& in, quail::geometry::ModuleStyle& out) {
  if (in.shape < 0 || in.shape > 5) {
    return false;
  }
  out = {
      .shape = static_cast<ModuleShape>(in.shape),
      .scale = in.scale,
      .radius = in.radius,
  };
  return true;
}

bool ToEye(const qr_eye_style& in, quail::geometry::EyeStyle& out) {
  if (in.shape < 0 || in.shape > 4 || !Flag(in.mirror)) {
    return false;
  }
  out = {
      .shape = static_cast<EyeShape>(in.shape),
      .radii = {in.radii[0], in.radii[1], in.radii[2], in.radii[3]},
      .mirror = in.mirror == 1,
  };
  return true;
}

bool ToGeometry(const qr_geometry_options& in,
                quail::geometry::GeometryOptions& out) {
  if (in.struct_size < sizeof(qr_geometry_options) ||
      !Flag(in.timing_as_data) || in.silhouette < 0 || in.silhouette > 4 ||
      !Flag(in.silhouette_fit) || in.silhouette_point_count < 0 ||
      in.silhouette_point_count > quail::geometry::kMaxOutlinePoints ||
      (in.silhouette_points == nullptr && in.silhouette_point_count > 0)) {
    return false;
  }
  out.quiet_zone = in.quiet_zone;
  out.timing_as_data = in.timing_as_data == 1;
  out.silhouette = {
      .kind = static_cast<quail::geometry::SilhouetteKind>(in.silhouette),
      .param = in.silhouette_param,
      .points =
          {
              in.silhouette_points,
              in.silhouette_points +
                  (static_cast<std::ptrdiff_t>(2) * in.silhouette_point_count),
          },
      .fit = static_cast<quail::geometry::SilhouetteFit>(in.silhouette_fit),
  };
  out.outer_padding = in.outer_padding;
  out.decoration_seed = in.decoration_seed;
  if (in.hidden_length < 0 || (in.hidden == nullptr && in.hidden_length > 0)) {
    return false;
  }
  out.hidden.assign(in.hidden, in.hidden + in.hidden_length);
  return ToModule(in.data, out.data) && ToModule(in.timing, out.timing) &&
         ToEye(in.finder_frame, out.finder_frame) &&
         ToEye(in.finder_ball, out.finder_ball) &&
         ToEye(in.alignment_frame, out.alignment_frame) &&
         ToEye(in.alignment_ball, out.alignment_ball) &&
         quail::geometry::ValidOptions(out);
}

bool Text(const char* data, int32_t length, std::string& out) {
  if (length < 0 || length > kMaxText || (data == nullptr && length > 0)) {
    return false;
  }
  out.assign(data == nullptr ? "" : data, static_cast<std::size_t>(length));
  return true;
}

bool ToStyle(const qr_export_options& in, quail::exporter::ExportStyle& out) {
  const auto rgba = [](const qr_rgba& c) {
    return quail::exporter::Rgba{.r = c.r, .g = c.g, .b = c.b, .a = c.a};
  };
  const std::span<const qr_rgba> fills(in.fills);
  for (std::size_t i = 0; i < out.fills.size(); ++i) {
    out.fills.at(i) = rgba(fills[i]);
  }
  out.background = rgba(in.background);
  out.background_radius = in.background_radius;
  out.background_outline = in.background_shape == 0;
  return in.background_radius >= 0 && Flag(in.background_shape);
}

bool ParseInput(const uint8_t* ir, int64_t ir_length,
                quail::geometry::Geometry& out) {
  std::span<const uint8_t> view;
  return quail::c_api::View(ir, ir_length, view) &&
         quail::geometry::ParseIr(view, out);
}

}

extern "C" {

int32_t qr_geometry_build(int32_t version, const uint8_t* modules,
                          int32_t modules_length,
                          const qr_geometry_options* options,
                          qr_buffer** out_ir) {
  return Guard([&]() -> int32_t {
    quail::geometry::GeometryOptions converted;
    if (out_ir == nullptr || options == nullptr || modules == nullptr ||
        version < 1 || version > 40 || !ToGeometry(*options, converted)) {
      return QR_ERR_INVALID_ARGUMENT;
    }
    const int32_t size = quail::encoder::SymbolSize(version);
    if (modules_length != size * size) {
      return QR_ERR_INVALID_ARGUMENT;
    }
    quail::encoder::QrCode code{
        .version = version,
        .ecc = quail::encoder::EccLevel::kMedium,
        .mask = 0,
        .size = size,
        .modules = {modules, modules + modules_length},
    };
    for (uint8_t& m : code.modules) {
      m = m != 0 ? 1 : 0;
    }
    quail::geometry::Geometry geometry;
    if (!quail::geometry::BuildGeometry(code, converted, geometry)) {
      return QR_ERR_INVALID_ARGUMENT;
    }
    return Emit(quail::geometry::SerializeIr(geometry), out_ir);
  });
}

int32_t qr_export_svg(const uint8_t* ir, int64_t ir_length,
                      const qr_export_options* options, qr_buffer** out_svg) {
  return Guard([&]() -> int32_t {
    quail::geometry::Geometry geometry;
    quail::exporter::SvgOptions svg;
    if (out_svg == nullptr || options == nullptr ||
        options->struct_size < sizeof(qr_export_options) ||
        !ParseInput(ir, ir_length, geometry) || !ToStyle(*options, svg.style) ||
        !Text(options->title, options->title_length, svg.title) ||
        !Text(options->description, options->description_length,
              svg.description) ||
        options->width_px < 0) {
      return QR_ERR_INVALID_ARGUMENT;
    }
    svg.width_px = options->width_px;
    const std::string text = quail::exporter::ExportSvg(geometry, svg);
    return Emit({text.begin(), text.end()}, out_svg);
  });
}

int32_t qr_export_pdf(const uint8_t* ir, int64_t ir_length,
                      const qr_export_options* options, qr_buffer** out_pdf) {
  return Guard([&]() -> int32_t {
    quail::geometry::Geometry geometry;
    quail::exporter::PdfOptions pdf;
    std::string ignored;
    if (out_pdf == nullptr || options == nullptr ||
        options->struct_size < sizeof(qr_export_options) ||
        !ParseInput(ir, ir_length, geometry) || !ToStyle(*options, pdf.style) ||
        !Text(options->title, options->title_length, pdf.title) ||
        !Text(options->description, options->description_length, ignored) ||
        options->module_points < 1 || options->module_points > 72) {
      return QR_ERR_INVALID_ARGUMENT;
    }
    pdf.module_points = options->module_points;
    return Emit(quail::exporter::ExportPdf(geometry, pdf), out_pdf);
  });
}

int32_t qr_rasterize(const uint8_t* ir, int64_t ir_length,
                     int32_t pixels_per_module, int32_t* out_width,
                     int32_t* out_height, qr_buffer** out_gray) {
  return Guard([&]() -> int32_t {
    quail::geometry::Geometry geometry;
    if (out_gray == nullptr || out_width == nullptr || out_height == nullptr ||
        !ParseInput(ir, ir_length, geometry)) {
      return QR_ERR_INVALID_ARGUMENT;
    }
    quail::raster::Raster image =
        quail::raster::Rasterize(geometry, pixels_per_module);
    if (image.gray.empty()) {
      return QR_ERR_INVALID_ARGUMENT;
    }
    *out_width = image.width;
    *out_height = image.height;
    return Emit(std::move(image.gray), out_gray);
  });
}

int32_t qr_roles(int32_t version, qr_buffer** out_roles) {
  return Guard([&]() -> int32_t {
    if (out_roles == nullptr || version < 1 || version > 40) {
      return QR_ERR_INVALID_ARGUMENT;
    }
    const auto info = quail::roles::Classify(version);
    std::vector<uint8_t> bytes(info.size() * 6);
    for (std::size_t i = 0; i < info.size(); ++i) {
      bytes[(4 * i)] = static_cast<uint8_t>(info[i].role);
      bytes[(4 * i) + 1] = info[i].group;
      bytes[(4 * i) + 2] = info[i].bit;
      bytes[(4 * i) + 3] = info[i].codeword >= 0 ? 1 : 0;
      const auto codeword = static_cast<uint16_t>(info[i].codeword);
      bytes[(4 * info.size()) + (2 * i)] =
          static_cast<uint8_t>(codeword & 0xFFU);
      bytes[(4 * info.size()) + (2 * i) + 1] =
          static_cast<uint8_t>(codeword >> 8U);
    }
    return Emit(std::move(bytes), out_roles);
  });
}
}
