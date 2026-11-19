/* SPDX-License-Identifier: Apache-2.0 */
#include <cstdint>
#include <utility>
#include <vector>

#include "quail.h"
#include "quail_buffer.h"

#if QUAIL_WITH_READER
#include "reader/frame.h"
#include "reader/read_options.h"
#include "reader/reader.h"
#endif

namespace {

#if QUAIL_WITH_READER
quail::reader::Frame ToFrame(const qr_frame& f) {
  return {
      .pixels = f.pixels,
      .length = f.length,
      .width = f.width,
      .height = f.height,
      .row_stride = f.row_stride,
      .format = static_cast<quail::reader::PixelFormat>(f.format),
      .rotation = f.rotation,
      .crop =
          {
              .left = f.crop_left,
              .top = f.crop_top,
              .width = f.crop_width,
              .height = f.crop_height,
          },
  };
}

int32_t ToStatus(quail::reader::Status status) {
  switch (status) {
    case quail::reader::Status::kOk:
      return QR_OK;
    case quail::reader::Status::kUnsupported:
      return QR_ERR_UNSUPPORTED;
    case quail::reader::Status::kFormatNotCompiled:
      return QR_ERR_FORMAT_NOT_COMPILED;
    case quail::reader::Status::kInvalidArgument:
      break;
  }
  return QR_ERR_INVALID_ARGUMENT;
}

quail::reader::ReadOptions ToOptions(const qr_read_options& o) {
  return {
      .formats = static_cast<uint32_t>(o.formats),
      .try_harder = o.try_harder != 0,
      .try_rotate = o.try_rotate != 0,
      .try_invert = o.try_invert != 0,
      .try_downscale = o.try_downscale != 0,
      .is_pure = o.is_pure != 0,
      .return_errors = o.return_errors != 0,
      .binarizer = o.binarizer,
      .downscale_threshold = o.downscale_threshold,
      .downscale_factor = o.downscale_factor,
      .max_symbols = o.max_symbols,
  };
}
#endif

bool ValidFormatValue(int32_t format) { return format >= 0 && format <= 2; }

}

extern "C" {

int32_t qr_read(const qr_frame* frame, const qr_read_options* options,
                qr_buffer** out) {
  if (out == nullptr) {
    return QR_ERR_INVALID_ARGUMENT;
  }
  *out = nullptr;
  if (frame == nullptr || options == nullptr ||
      frame->struct_size < sizeof(qr_frame) ||
      options->struct_size < sizeof(qr_read_options) ||
      !ValidFormatValue(frame->format)) {
    return QR_ERR_INVALID_ARGUMENT;
  }
#if QUAIL_WITH_READER
  return quail::c_api::Guard([&] {
    std::vector<uint8_t> bytes;
    const auto status =
        quail::reader::Read(ToFrame(*frame), ToOptions(*options), bytes);
    if (status != quail::reader::Status::kOk) {
      return ToStatus(status);
    }
    return quail::c_api::Emit(std::move(bytes), out);
  });
#else
  return QR_ERR_UNSUPPORTED;
#endif
}
}
