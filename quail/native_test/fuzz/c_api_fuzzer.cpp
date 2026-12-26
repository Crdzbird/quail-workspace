/* SPDX-License-Identifier: Apache-2.0 */
#include <array>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <vector>

#include "quail.h"

namespace {

template <typename T>
T Take(const uint8_t*& data, std::size_t& size) {
  T value{};
  const std::size_t n = size < sizeof(T) ? size : sizeof(T);
  std::memcpy(&value, data, n);
  data += n;
  size -= n;
  return value;
}

}

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, std::size_t size) {
  auto geometry = Take<qr_geometry_options>(data, size);
  auto exports = Take<qr_export_options>(data, size);
  geometry.hidden = nullptr;
  geometry.hidden_length = 0;
  const auto outline = Take<std::array<int32_t, 32>>(data, size);
  geometry.silhouette_points = outline.data();
  geometry.silhouette_point_count = geometry.silhouette_point_count % 17;
  const auto palette = Take<std::array<qr_rgba, 16>>(data, size);
  const auto colors = Take<std::array<qr_rgba, 16>>(data, size);
  const auto stops = Take<std::array<int32_t, 16>>(data, size);
  exports.palette = palette.data();
  exports.palette_length %= 18;
  exports.gradient_colors = colors.data();
  exports.gradient_length %= 18;
  exports.gradient_stops =
      exports.gradient_angle % 2 == 0 ? stops.data() : nullptr;
  const auto pick = Take<uint8_t>(data, size);
  geometry.struct_size =
      (pick & 1U) != 0 ? sizeof(geometry) : geometry.struct_size;
  exports.struct_size =
      (pick & 2U) != 0 ? sizeof(exports) : exports.struct_size;
  exports.title = nullptr;
  exports.title_length = 0;
  exports.description = nullptr;
  exports.description_length = 0;
  const int32_t version = 1 + (pick % 40);
  const int32_t side = (version * 4) + 17;
  std::vector<uint8_t> modules(static_cast<std::size_t>(side * side));
  for (std::size_t i = 0; i < modules.size() && i < size; ++i) {
    modules[i] = data[i] & 1U;
  }
  qr_buffer* ir = nullptr;
  if (qr_geometry_build(version, modules.data(),
                        static_cast<int32_t>(modules.size()), &geometry,
                        &ir) == QR_OK) {
    qr_buffer* out = nullptr;
    if (qr_export_svg(qr_buffer_data(ir), qr_buffer_size(ir), &exports, &out) ==
        QR_OK) {
      qr_buffer_free(out);
    }
    out = nullptr;
    if (qr_export_pdf(qr_buffer_data(ir), qr_buffer_size(ir), &exports, &out) ==
        QR_OK) {
      qr_buffer_free(out);
    }
    int32_t w = 0;
    int32_t h = 0;
    out = nullptr;
    if (qr_rasterize(qr_buffer_data(ir), qr_buffer_size(ir), 1 + (pick % 3), &w,
                     &h, &out) == QR_OK) {
      qr_buffer_free(out);
    }
    qr_analysis analysis{};
    analysis.struct_size = sizeof(analysis);
    if (version <= 10) {
      qr_analyze(version, pick % 4, modules.data(), nullptr, qr_buffer_data(ir),
                 qr_buffer_size(ir), &analysis);
    }
    qr_buffer_free(ir);
  }
  auto envelope = Take<qr_envelope_input>(data, size);
  envelope.struct_size =
      (pick & 4U) != 0 ? sizeof(envelope) : envelope.struct_size;
  uint32_t violations = 0;
  qr_envelope_check(&geometry, &envelope, &violations);
  qr_analysis loose{};
  loose.struct_size = sizeof(loose);
  qr_analyze(version, pick % 4, modules.data(), nullptr, data,
             static_cast<int64_t>(size), &loose);
  auto logo = Take<qr_logo_options>(data, size);
  logo.struct_size = sizeof(logo);
  logo.shape = static_cast<int32_t>(static_cast<uint32_t>(logo.shape) % 3U);
  logo.keep_alignment = pick & 1U;
  const auto art = Take<std::array<uint8_t, 64>>(data, size);
  logo.artwork = (pick & 2U) != 0 ? art.data() : nullptr;
  logo.artwork_width = logo.artwork == nullptr ? 0 : 1 + ((pick >> 3) % 8U);
  logo.artwork_height = logo.artwork == nullptr ? 0 : 1 + ((pick >> 6) % 8U);
  qr_logo_result result{};
  result.struct_size = sizeof(result);
  qr_buffer* hidden = nullptr;
  if (qr_logo_solve(version, pick % 4, &logo, &result, &hidden) == QR_OK) {
    qr_buffer_free(hidden);
  }
  qr_buffer* raw = nullptr;
  if (qr_export_svg(data, static_cast<int64_t>(size), &exports, &raw) ==
      QR_OK) {
    qr_buffer_free(raw);
  }
  return 0;
}
