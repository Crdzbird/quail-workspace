/* SPDX-License-Identifier: Apache-2.0 */
#include <algorithm>
#include <cstdint>
#include <string>

#include "quail.h"

#if QUAIL_WITH_READER
#include "ReadBarcode.h"
#endif

namespace {

constexpr int32_t kMaxImageSide = 16384;

bool ValidGray8(const uint8_t* pixels, int32_t width, int32_t height,
                int32_t row_stride) {
  return pixels != nullptr && width > 0 && height > 0 &&
         width <= kMaxImageSide && height <= kMaxImageSide &&
         row_stride >= width && row_stride <= kMaxImageSide * 4;
}

int32_t CopyText(const std::string& value, uint8_t* text, int32_t text_capacity,
                 int32_t* text_length) {
  const auto size = static_cast<int32_t>(value.size());
  *text_length = size;
  if (size > text_capacity) {
    return QR_ERR_BUFFER_TOO_SMALL;
  }
  if (size > 0) {
    std::copy_n(value.data(), value.size(), text);
  }
  return QR_OK;
}

}

extern "C" {

uint32_t qr_abi_version(void) {
  return (static_cast<uint32_t>(QR_ABI_MAJOR) << 16U) |
         static_cast<uint32_t>(QR_ABI_MINOR);
}

int32_t qr_has_reader(void) { return QUAIL_WITH_READER ? 1 : 0; }

int32_t qr_spike_decode_gray8(const uint8_t* pixels, int32_t width,
                              int32_t height, int32_t row_stride, uint8_t* text,
                              int32_t text_capacity, int32_t* text_length) {
  if (!ValidGray8(pixels, width, height, row_stride) ||
      text_length == nullptr || text_capacity < 0 ||
      (text == nullptr && text_capacity > 0)) {
    return QR_ERR_INVALID_ARGUMENT;
  }
#if QUAIL_WITH_READER
  try {
    const ZXing::ImageView image(pixels, width, height, ZXing::ImageFormat::Lum,
                                 row_stride);
    const auto options =
        ZXing::ReaderOptions().formats(ZXing::BarcodeFormat::QRCode);
    const auto barcode = ZXing::ReadBarcode(image, options);
    if (!barcode.isValid()) {
      *text_length = 0;
      return QR_ERR_NOT_FOUND;
    }
    return CopyText(barcode.text(), text, text_capacity, text_length);
  } catch (...) {
    *text_length = 0;
    return QR_ERR_INTERNAL;
  }
#else
  CopyText(std::string(), text, text_capacity, text_length);
  return QR_ERR_UNSUPPORTED;
#endif
}
}
