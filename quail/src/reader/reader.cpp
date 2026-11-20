/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/reader.h"

#include <algorithm>
#include <cstdint>
#include <vector>

#include "ImageView.h"
#include "ReadBarcode.h"
#include "reader/frame.h"
#include "reader/read_options.h"
#include "reader/result_writer.h"
#include "reader/second_chance.h"
#include "reader/symbol.h"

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
  const auto barcodes = ZXing::ReadBarcodes(image, zx);
  std::vector<Symbol> symbols;
  for (const auto& b : barcodes) {
    symbols.push_back(FromBarcode(b));
  }
  const auto decoded = static_cast<int32_t>(std::ranges::count_if(
      barcodes, [](const auto& b) { return b.isValid(); }));
  if (options.second_chance && decoded < options.max_symbols) {
    int32_t room = options.max_symbols - decoded;
    for (const auto& extra :
         SecondChance(image, options.hidden, options.max_symbols + decoded)) {
      const bool known = std::ranges::any_of(symbols, [&](const Symbol& s) {
        return s.error == 0 && s.bytes == extra.bytes;
      });
      if (!known && room > 0) {
        symbols.push_back(extra);
        --room;
      }
    }
  }
  out = WriteSymbols(symbols, frame);
  return Status::kOk;
}

}
