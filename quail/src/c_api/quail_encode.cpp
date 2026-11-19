/* SPDX-License-Identifier: Apache-2.0 */
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <span>

#include "encoder/encoder.h"
#include "quail.h"
#include "quail_buffer.h"

namespace {

using quail::encoder::EccLevel;
using quail::encoder::EciPolicy;
using quail::encoder::EncodeOptions;
using quail::encoder::ErrorCode;

constexpr int32_t kMaxPayload = 65536;

bool ToOptions(const qr_encode_options& in, EncodeOptions& out) {
  if (in.ecc < 0 || in.ecc > 3 || in.eci < 0 || in.eci > 2 ||
      (in.boost_ecc != 0 && in.boost_ecc != 1) ||
      (in.binary != 0 && in.binary != 1)) {
    return false;
  }
  out.ecc = static_cast<EccLevel>(in.ecc);
  out.min_version = in.min_version;
  out.max_version = in.max_version;
  out.mask = in.mask;
  out.boost_ecc = in.boost_ecc == 1;
  out.eci = static_cast<EciPolicy>(in.eci);
  return true;
}

int32_t ToStatus(ErrorCode code) {
  switch (code) {
    case ErrorCode::kOk:
      return QR_OK;
    case ErrorCode::kCapacityExceeded:
      return QR_ERR_CAPACITY_EXCEEDED;
    case ErrorCode::kInvalidUtf8:
      return QR_ERR_INVALID_UTF8;
    case ErrorCode::kEmptyPayload:
      return QR_ERR_EMPTY_PAYLOAD;
    case ErrorCode::kInvalidArgument:
    case ErrorCode::kInvalidKanji:
      return QR_ERR_INVALID_ARGUMENT;
  }
  return QR_ERR_INTERNAL;
}

}

extern "C" int32_t qr_encode(const uint8_t* data, int32_t length,
                             const qr_encode_options* options, uint8_t* modules,
                             int32_t modules_capacity, qr_encode_info* info) {
  EncodeOptions converted;
  if (options == nullptr || info == nullptr ||
      options->struct_size < sizeof(qr_encode_options) ||
      info->struct_size < sizeof(qr_encode_info) || length < 0 ||
      length > kMaxPayload || (data == nullptr && length > 0) ||
      modules_capacity < 0 || (modules == nullptr && modules_capacity > 0) ||
      !ToOptions(*options, converted)) {
    return QR_ERR_INVALID_ARGUMENT;
  }
  return quail::c_api::Guard([&]() -> int32_t {
    const std::span<const uint8_t> payload(data,
                                           static_cast<std::size_t>(length));
    const auto result = options->binary == 1
                            ? quail::encoder::EncodeBinary(payload, converted)
                            : quail::encoder::EncodeText(payload, converted);
    info->required_bits = result.error().required_bits;
    info->capacity_bits = result.error().capacity_bits;
    if (!result.ok()) {
      return ToStatus(result.error().code);
    }
    const auto& code = result.value();
    info->version = code.version;
    info->ecc = static_cast<int32_t>(code.ecc);
    info->mask = code.mask;
    info->size = code.size;
    if (static_cast<std::size_t>(modules_capacity) < code.modules.size()) {
      return QR_ERR_BUFFER_TOO_SMALL;
    }
    std::ranges::copy(code.modules, modules);
    return QR_OK;
  });
}
