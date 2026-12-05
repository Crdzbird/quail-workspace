/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry_input.h"

#include <cstddef>
#include <cstdint>
#include <span>

#include "geometry/path_ir.h"
#include "geometry/silhouette.h"
#include "quail_buffer.h"

namespace quail::c_api {
namespace {

using quail::geometry::EyeShape;
using quail::geometry::ModuleShape;

bool ToModule(const qr_module_style& in, quail::geometry::ModuleStyle& out) {
  if (in.shape < 0 || in.shape > 9) {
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
  if (in.shape < 0 || in.shape > 8 || !Flag(in.mirror)) {
    return false;
  }
  out = {
      .shape = static_cast<EyeShape>(in.shape),
      .radii = {in.radii[0], in.radii[1], in.radii[2], in.radii[3]},
      .mirror = in.mirror == 1,
  };
  return true;
}

}

bool ToGeometry(const qr_geometry_options& in,
                quail::geometry::GeometryOptions& out) {
  if (in.struct_size < sizeof(qr_geometry_options) ||
      !Flag(in.timing_as_data) || in.silhouette < 0 || in.silhouette > 4 ||
      in.silhouette_fit < 0 || in.silhouette_fit > 2 ||
      !Flag(in.silhouette_placement) || !Flag(in.decoration_pattern) ||
      !Flag(in.pattern_finders) || in.pattern_style < 0 ||
      in.pattern_style > 7 || in.silhouette_point_count < 0 ||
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
      .placement = static_cast<quail::geometry::SilhouettePlacement>(
          in.silhouette_placement),
  };
  out.outer_padding = in.outer_padding;
  out.decoration_seed = in.decoration_seed;
  out.decoration_pattern =
      static_cast<quail::geometry::DecorationPattern>(in.decoration_pattern);
  out.ring_band = in.ring_band;
  out.palette_size = in.palette_size;
  out.palette_seed = in.palette_seed;
  out.pattern = {
      .style = static_cast<quail::geometry::PatternStyle>(in.pattern_style),
      .pitch =
          in.pattern_style == 0 ? quail::geometry::kUnit / 4 : in.pattern_pitch,
      .light = in.pattern_light,
      .dark = in.pattern_dark,
      .patterned_finders = in.pattern_finders == 1,
  };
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

bool Flag(int32_t v) { return v == 0 || v == 1; }

bool ParseInput(const uint8_t* ir, int64_t ir_length,
                quail::geometry::Geometry& out) {
  std::span<const uint8_t> view;
  return quail::c_api::View(ir, ir_length, view) &&
         quail::geometry::ParseIr(view, out);
}

}
