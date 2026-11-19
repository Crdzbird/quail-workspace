/* SPDX-License-Identifier: Apache-2.0 */
#include <cstddef>
#include <cstdint>
#include <cstring>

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
  auto frame = Take<qr_frame>(data, size);
  auto options = Take<qr_read_options>(data, size);
  const auto pick = Take<uint8_t>(data, size);
  frame.struct_size = (pick & 1U) != 0 ? sizeof(frame) : frame.struct_size;
  options.struct_size =
      (pick & 2U) != 0 ? sizeof(options) : options.struct_size;
  options.hint_hidden = nullptr;
  options.hint_hidden_length = 0;
  if ((pick & 8U) != 0 && size > 0) {
    options.hint_hidden = data;
    options.hint_hidden_length = static_cast<int64_t>(size < 441 ? size : 441);
  }
  frame.pixels = size == 0 ? nullptr : data;
  frame.length = static_cast<int64_t>(size);
  if ((pick & 4U) != 0) {
    frame.width = 1 + static_cast<int32_t>(frame.width & 0xFF);
    frame.height = 1 + static_cast<int32_t>(frame.height & 0xFF);
    frame.row_stride = frame.width * ((frame.format & 1) != 0 ? 4 : 1);
  }
  qr_buffer* out = nullptr;
  const int32_t status = qr_read(&frame, &options, &out);
  if (status == QR_OK && qr_buffer_size(out) < 8) {
    __builtin_trap();
  }
  qr_buffer_free(out);
  return 0;
}
