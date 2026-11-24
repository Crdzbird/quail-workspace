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
#include "geometry/palette.h"
#include "geometry/path_ir.h"
#include "geometry_input.h"
#include "quail.h"
#include "quail_buffer.h"
#include "raster/rasterizer.h"
#include "roles/roles.h"

namespace {

using quail::c_api::Emit;
using quail::c_api::Flag;
using quail::c_api::Guard;
using quail::c_api::ParseInput;
using quail::c_api::ToGeometry;

constexpr int32_t kMaxText = 4096;

bool Text(const char* data, int32_t length, std::string& out) {
  if (length < 0 || length > kMaxText || (data == nullptr && length > 0)) {
    return false;
  }
  out.assign(data == nullptr ? "" : data, static_cast<std::size_t>(length));
  return true;
}

constexpr int32_t kMaxGradient = 16;
constexpr int32_t kStopEnd = 65536;

/// Reads the gradient of ABI 0.13 (ADR 0028) into `out`.
bool ToGradient(const qr_export_options& in, quail::exporter::Gradient& out) {
  const int32_t n = in.gradient_length;
  if (n < 0 || n == 1 || n > kMaxGradient ||
      (in.gradient_colors == nullptr && n > 0) ||
      (in.gradient_roles >> 7U) != 0) {
    return false;
  }
  out = {};
  if (n == 0) {
    return true;
  }
  const auto count = static_cast<std::size_t>(n);
  for (const qr_rgba& c : std::span<const qr_rgba>(in.gradient_colors, count)) {
    out.colors.push_back({.r = c.r, .g = c.g, .b = c.b, .a = c.a});
  }
  if (in.gradient_stops != nullptr) {
    int32_t last = 0;
    for (const int32_t stop :
         std::span<const int32_t>(in.gradient_stops, count)) {
      if (stop < last || stop > kStopEnd) {
        return false;
      }
      out.stops.push_back(stop);
      last = stop;
    }
  }
  out.roles = in.gradient_roles;
  out.angle = in.gradient_angle;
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
  if (in.palette_length < 0 ||
      in.palette_length > quail::geometry::kMaxPalette ||
      (in.palette == nullptr && in.palette_length > 0)) {
    return false;
  }
  const std::span<const qr_rgba> palette(
      in.palette, static_cast<std::size_t>(in.palette_length));
  out.palette.clear();
  for (const qr_rgba& c : palette) {
    out.palette.push_back(rgba(c));
  }
  return in.background_radius >= 0 && Flag(in.background_shape) &&
         ToGradient(in, out.gradient);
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
