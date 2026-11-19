/* SPDX-License-Identifier: Apache-2.0 */
#include "quail_buffer.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <utility>
#include <vector>

namespace quail::c_api {

int32_t Emit(std::vector<uint8_t>&& bytes, qr_buffer** out) {
  *out = std::make_unique<qr_buffer>(qr_buffer{std::move(bytes)}).release();
  return QR_OK;
}

bool View(const uint8_t* data, int64_t length, std::span<const uint8_t>& out) {
  constexpr int64_t kMaxInput = 1073741824;
  if (length < 0 || length > kMaxInput || (data == nullptr && length > 0)) {
    return false;
  }
  out = std::span<const uint8_t>(data, static_cast<std::size_t>(length));
  return true;
}

}

extern "C" {

const char* qr_status_message(int32_t status) {
  constexpr std::array<const char*, 11> kMessages = {
      "ok",
      "invalid argument",
      "buffer too small",
      "not found",
      "internal error",
      "unsupported in this build",
      "payload exceeds the capacity of the allowed versions",
      "payload is not valid UTF-8",
      "payload is empty",
      "out of memory",
      "format not compiled into this build",
  };
  if (status < 0 || static_cast<std::size_t>(status) >= kMessages.size()) {
    return "unknown status";
  }
  return kMessages.at(static_cast<std::size_t>(status));
}

const uint8_t* qr_buffer_data(const qr_buffer* buffer) {
  return buffer == nullptr ? nullptr : buffer->bytes.data();
}

int64_t qr_buffer_size(const qr_buffer* buffer) {
  return buffer == nullptr ? 0 : static_cast<int64_t>(buffer->bytes.size());
}

void qr_buffer_free(qr_buffer* buffer) {
  const std::unique_ptr<qr_buffer> owned(buffer);
}
}
