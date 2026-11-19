/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/reader.h"

#include <cstdint>
#include <vector>

#include "ImageView.h"
#include "ReadBarcode.h"
#include "reader/frame.h"
#include "reader/read_options.h"
#include "reader/result_writer.h"

namespace quail::reader {
namespace {

ZXing::ImageFormat ImageFormatOf(PixelFormat format) {
  switch (format) {
    case PixelFormat::kRgba8888:
      return ZXing::ImageFormat::RGBA;
    case PixelFormat::kBgra8888:
      return ZXing::ImageFormat::BGRA;
    case PixelFormat::kGray8:
      break;
  }
  return ZXing::ImageFormat::Lum;
}

}

Status Read(const Frame& frame, const ReadOptions& options,
            std::vector<uint8_t>& out) {
  if (!ValidFrame(frame)) {
    return Status::kInvalidArgument;
  }
  ZXing::ReaderOptions zx;
  const Status status = ToZxing(options, zx);
  if (status != Status::kOk) {
    return status;
  }
  const Rect crop = EffectiveCrop(frame);
  const ZXing::ImageView image =
      ZXing::ImageView(frame.pixels, frame.width, frame.height,
                       ImageFormatOf(frame.format), frame.row_stride)
          .cropped(crop.left, crop.top, crop.width, crop.height)
          .rotated(frame.rotation);
  out = WriteResults(ZXing::ReadBarcodes(image, zx), frame);
  return Status::kOk;
}

}
