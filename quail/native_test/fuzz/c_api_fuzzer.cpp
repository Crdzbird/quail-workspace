/* SPDX-License-Identifier: Apache-2.0 */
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
    qr_buffer_free(ir);
  }
  qr_buffer* raw = nullptr;
  if (qr_export_svg(data, static_cast<int64_t>(size), &exports, &raw) ==
      QR_OK) {
    qr_buffer_free(raw);
  }
  return 0;
}
