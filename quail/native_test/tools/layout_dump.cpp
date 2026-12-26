/* SPDX-License-Identifier: Apache-2.0 */
/* Prints the size and field offsets of every C ABI struct as JSON, so the
   Dart layout tables can be checked against the compiler (ADR 0023). Built
   natively and with Emscripten. */
#include <cstddef>
#include <cstdio>

#include "c_api/quail.h"

namespace {

bool first_struct = true;
bool first_field = true;

void Begin(const char* name, std::size_t size) {
  std::printf("%s\n  \"%s\": {\"size\": %zu, \"fields\": {",
              first_struct ? "" : ",", name, size);
  first_struct = false;
  first_field = true;
}

void Field(const char* name, std::size_t offset) {
  std::printf("%s\"%s\": %zu", first_field ? "" : ", ", name, offset);
  first_field = false;
}

void End() { std::printf("}}"); }

}

int main() {
  std::printf("{");
  Begin("qr_module_style", sizeof(qr_module_style));
  Field("shape", offsetof(qr_module_style, shape));
  Field("scale", offsetof(qr_module_style, scale));
  Field("radius", offsetof(qr_module_style, radius));
  End();
  Begin("qr_eye_style", sizeof(qr_eye_style));
  Field("shape", offsetof(qr_eye_style, shape));
  Field("radii", offsetof(qr_eye_style, radii));
  Field("mirror", offsetof(qr_eye_style, mirror));
  End();
  Begin("qr_geometry_options", sizeof(qr_geometry_options));
  Field("struct_size", offsetof(qr_geometry_options, struct_size));
  Field("quiet_zone", offsetof(qr_geometry_options, quiet_zone));
  Field("data", offsetof(qr_geometry_options, data));
  Field("timing_as_data", offsetof(qr_geometry_options, timing_as_data));
  Field("timing", offsetof(qr_geometry_options, timing));
  Field("finder_frame", offsetof(qr_geometry_options, finder_frame));
  Field("finder_ball", offsetof(qr_geometry_options, finder_ball));
  Field("alignment_frame", offsetof(qr_geometry_options, alignment_frame));
  Field("alignment_ball", offsetof(qr_geometry_options, alignment_ball));
  Field("silhouette", offsetof(qr_geometry_options, silhouette));
  Field("decoration_seed", offsetof(qr_geometry_options, decoration_seed));
  Field("hidden", offsetof(qr_geometry_options, hidden));
  Field("hidden_length", offsetof(qr_geometry_options, hidden_length));
  Field("silhouette_param", offsetof(qr_geometry_options, silhouette_param));
  Field("silhouette_points", offsetof(qr_geometry_options, silhouette_points));
  Field("silhouette_point_count",
        offsetof(qr_geometry_options, silhouette_point_count));
  Field("silhouette_fit", offsetof(qr_geometry_options, silhouette_fit));
  Field("outer_padding", offsetof(qr_geometry_options, outer_padding));
  Field("silhouette_placement",
        offsetof(qr_geometry_options, silhouette_placement));
  Field("decoration_pattern",
        offsetof(qr_geometry_options, decoration_pattern));
  Field("ring_band", offsetof(qr_geometry_options, ring_band));
  Field("palette_size", offsetof(qr_geometry_options, palette_size));
  Field("palette_seed", offsetof(qr_geometry_options, palette_seed));
  Field("pattern_style", offsetof(qr_geometry_options, pattern_style));
  Field("pattern_pitch", offsetof(qr_geometry_options, pattern_pitch));
  Field("pattern_light", offsetof(qr_geometry_options, pattern_light));
  Field("pattern_dark", offsetof(qr_geometry_options, pattern_dark));
  Field("pattern_finders", offsetof(qr_geometry_options, pattern_finders));
  End();
  Begin("qr_logo_options", sizeof(qr_logo_options));
  Field("struct_size", offsetof(qr_logo_options, struct_size));
  Field("center_x", offsetof(qr_logo_options, center_x));
  Field("center_y", offsetof(qr_logo_options, center_y));
  Field("width", offsetof(qr_logo_options, width));
  Field("height", offsetof(qr_logo_options, height));
  Field("shape", offsetof(qr_logo_options, shape));
  Field("corner_radius", offsetof(qr_logo_options, corner_radius));
  Field("padding", offsetof(qr_logo_options, padding));
  Field("budget_numerator", offsetof(qr_logo_options, budget_numerator));
  Field("budget_denominator", offsetof(qr_logo_options, budget_denominator));
  Field("keep_alignment", offsetof(qr_logo_options, keep_alignment));
  Field("artwork", offsetof(qr_logo_options, artwork));
  Field("artwork_width", offsetof(qr_logo_options, artwork_width));
  Field("artwork_height", offsetof(qr_logo_options, artwork_height));
  End();
  Begin("qr_logo_result", sizeof(qr_logo_result));
  Field("struct_size", offsetof(qr_logo_result, struct_size));
  Field("verdict", offsetof(qr_logo_result, verdict));
  Field("worst_affected", offsetof(qr_logo_result, worst_affected));
  Field("allowed", offsetof(qr_logo_result, allowed));
  Field("max_width", offsetof(qr_logo_result, max_width));
  Field("max_height", offsetof(qr_logo_result, max_height));
  Field("kept_alignment", offsetof(qr_logo_result, kept_alignment));
  End();
  Begin("qr_check", sizeof(qr_check));
  Field("value", offsetof(qr_check, value));
  Field("ideal", offsetof(qr_check, ideal));
  Field("warn", offsetof(qr_check, warn));
  Field("fail", offsetof(qr_check, fail));
  Field("margin", offsetof(qr_check, margin));
  End();
  Begin("qr_analysis", sizeof(qr_analysis));
  Field("struct_size", offsetof(qr_analysis, struct_size));
  Field("score", offsetof(qr_analysis, score));
  Field("verdict", offsetof(qr_analysis, verdict));
  Field("flags", offsetof(qr_analysis, flags));
  Field("wrong_modules", offsetof(qr_analysis, wrong_modules));
  Field("hidden_modules", offsetof(qr_analysis, hidden_modules));
  Field("checks", offsetof(qr_analysis, checks));
  End();
  Begin("qr_envelope_input", sizeof(qr_envelope_input));
  Field("struct_size", offsetof(qr_envelope_input, struct_size));
  Field("logo", offsetof(qr_envelope_input, logo));
  Field("contrast_milli", offsetof(qr_envelope_input, contrast_milli));
  Field("module_pixels_milli",
        offsetof(qr_envelope_input, module_pixels_milli));
  Field("inverted", offsetof(qr_envelope_input, inverted));
  Field("unmeasured", offsetof(qr_envelope_input, unmeasured));
  End();
  Begin("qr_rgba", sizeof(qr_rgba));
  Field("r", offsetof(qr_rgba, r));
  Field("g", offsetof(qr_rgba, g));
  Field("b", offsetof(qr_rgba, b));
  Field("a", offsetof(qr_rgba, a));
  End();
  Begin("qr_export_options", sizeof(qr_export_options));
  Field("struct_size", offsetof(qr_export_options, struct_size));
  Field("fills", offsetof(qr_export_options, fills));
  Field("background", offsetof(qr_export_options, background));
  Field("background_radius", offsetof(qr_export_options, background_radius));
  Field("width_px", offsetof(qr_export_options, width_px));
  Field("module_points", offsetof(qr_export_options, module_points));
  Field("title", offsetof(qr_export_options, title));
  Field("title_length", offsetof(qr_export_options, title_length));
  Field("description", offsetof(qr_export_options, description));
  Field("description_length", offsetof(qr_export_options, description_length));
  Field("background_shape", offsetof(qr_export_options, background_shape));
  Field("palette", offsetof(qr_export_options, palette));
  Field("palette_length", offsetof(qr_export_options, palette_length));
  Field("gradient_roles", offsetof(qr_export_options, gradient_roles));
  Field("gradient_angle", offsetof(qr_export_options, gradient_angle));
  Field("gradient_colors", offsetof(qr_export_options, gradient_colors));
  Field("gradient_stops", offsetof(qr_export_options, gradient_stops));
  Field("gradient_length", offsetof(qr_export_options, gradient_length));
  End();
  Begin("qr_encode_options", sizeof(qr_encode_options));
  Field("struct_size", offsetof(qr_encode_options, struct_size));
  Field("ecc", offsetof(qr_encode_options, ecc));
  Field("min_version", offsetof(qr_encode_options, min_version));
  Field("max_version", offsetof(qr_encode_options, max_version));
  Field("mask", offsetof(qr_encode_options, mask));
  Field("boost_ecc", offsetof(qr_encode_options, boost_ecc));
  Field("eci", offsetof(qr_encode_options, eci));
  Field("binary", offsetof(qr_encode_options, binary));
  End();
  Begin("qr_encode_info", sizeof(qr_encode_info));
  Field("struct_size", offsetof(qr_encode_info, struct_size));
  Field("version", offsetof(qr_encode_info, version));
  Field("ecc", offsetof(qr_encode_info, ecc));
  Field("mask", offsetof(qr_encode_info, mask));
  Field("size", offsetof(qr_encode_info, size));
  Field("required_bits", offsetof(qr_encode_info, required_bits));
  Field("capacity_bits", offsetof(qr_encode_info, capacity_bits));
  End();
  Begin("qr_frame", sizeof(qr_frame));
  Field("struct_size", offsetof(qr_frame, struct_size));
  Field("pixels", offsetof(qr_frame, pixels));
  Field("length", offsetof(qr_frame, length));
  Field("width", offsetof(qr_frame, width));
  Field("height", offsetof(qr_frame, height));
  Field("row_stride", offsetof(qr_frame, row_stride));
  Field("format", offsetof(qr_frame, format));
  Field("rotation", offsetof(qr_frame, rotation));
  Field("crop_left", offsetof(qr_frame, crop_left));
  Field("crop_top", offsetof(qr_frame, crop_top));
  Field("crop_width", offsetof(qr_frame, crop_width));
  Field("crop_height", offsetof(qr_frame, crop_height));
  End();
  Begin("qr_read_options", sizeof(qr_read_options));
  Field("struct_size", offsetof(qr_read_options, struct_size));
  Field("formats", offsetof(qr_read_options, formats));
  Field("try_harder", offsetof(qr_read_options, try_harder));
  Field("try_rotate", offsetof(qr_read_options, try_rotate));
  Field("try_invert", offsetof(qr_read_options, try_invert));
  Field("try_downscale", offsetof(qr_read_options, try_downscale));
  Field("is_pure", offsetof(qr_read_options, is_pure));
  Field("return_errors", offsetof(qr_read_options, return_errors));
  Field("binarizer", offsetof(qr_read_options, binarizer));
  Field("downscale_threshold", offsetof(qr_read_options, downscale_threshold));
  Field("downscale_factor", offsetof(qr_read_options, downscale_factor));
  Field("max_symbols", offsetof(qr_read_options, max_symbols));
  Field("second_chance", offsetof(qr_read_options, second_chance));
  Field("hint_hidden", offsetof(qr_read_options, hint_hidden));
  Field("hint_hidden_length", offsetof(qr_read_options, hint_hidden_length));
  End();
  Begin("qr_quality", sizeof(qr_quality));
  Field("struct_size", offsetof(qr_quality, struct_size));
  Field("sharpness", offsetof(qr_quality, sharpness));
  Field("contrast", offsetof(qr_quality, contrast));
  Field("brightness", offsetof(qr_quality, brightness));
  Field("glare", offsetof(qr_quality, glare));
  End();
  std::printf("\n}\n");
  return 0;
}
