/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/read_options.h"

#include <cstdint>
#include <utility>
#include <vector>

#include "BarcodeFormat.h"
#include "Version.h"

namespace quail::reader {
namespace {

struct Group {
  uint32_t bit;
  ZXing::BarcodeFormat format;
  bool compiled;
};

std::vector<Group> Groups() {
  return {
      {
          .bit = kFormatQr,
          .format = ZXing::BarcodeFormat::QRCodeModel2,
          .compiled = ZXING_ENABLE_QRCODE != 0,
      },
      {
          .bit = kFormatMicroQr,
          .format = ZXing::BarcodeFormat::MicroQRCode,
          .compiled = ZXING_ENABLE_QRCODE != 0,
      },
      {
          .bit = kFormatRmqr,
          .format = ZXing::BarcodeFormat::RMQRCode,
          .compiled = ZXING_ENABLE_QRCODE != 0,
      },
      {
          .bit = kFormatLinear,
          .format = ZXing::BarcodeFormat::AllLinear,
          .compiled = ZXING_ENABLE_1D != 0,
      },
      {
          .bit = kFormatAztec,
          .format = ZXing::BarcodeFormat::Aztec,
          .compiled = ZXING_ENABLE_AZTEC != 0,
      },
      {
          .bit = kFormatDataMatrix,
          .format = ZXing::BarcodeFormat::DataMatrix,
          .compiled = ZXING_ENABLE_DATAMATRIX != 0,
      },
      {
          .bit = kFormatMaxiCode,
          .format = ZXing::BarcodeFormat::MaxiCode,
          .compiled = ZXING_ENABLE_MAXICODE != 0,
      },
      {
          .bit = kFormatPdf417,
          .format = ZXing::BarcodeFormat::PDF417,
          .compiled = ZXING_ENABLE_PDF417 != 0,
      },
  };
}

bool InRange(int32_t value, int32_t low, int32_t high) {
  return value >= low && value <= high;
}

}

Status ToZxing(const ReadOptions& options, ZXing::ReaderOptions& out) {
  if ((options.formats & ~kFormatAll) != 0U || options.formats == 0U ||
      !InRange(options.binarizer, 0, 3) ||
      !InRange(options.downscale_threshold, 0, 65535) ||
      !InRange(options.downscale_factor, 2, 8) ||
      !InRange(options.max_symbols, 1, kMaxSymbols)) {
    return Status::kInvalidArgument;
  }
  std::vector<ZXing::BarcodeFormat> formats;
  for (const Group& group : Groups()) {
    if ((options.formats & group.bit) == 0U) {
      continue;
    }
    if (!group.compiled) {
      return Status::kFormatNotCompiled;
    }
    formats.push_back(group.format);
    if (group.bit == kFormatQr) {
      formats.push_back(ZXing::BarcodeFormat::QRCodeModel1);
    }
  }
  out.formats(ZXing::BarcodeFormats(std::move(formats)))
      .tryHarder(options.try_harder)
      .tryRotate(options.try_rotate)
      .tryInvert(options.try_invert)
      .tryDownscale(options.try_downscale)
      .isPure(options.is_pure)
      .returnErrors(options.return_errors)
      .binarizer(static_cast<ZXing::Binarizer>(options.binarizer))
      .downscaleThreshold(static_cast<uint16_t>(options.downscale_threshold))
      .downscaleFactor(static_cast<uint8_t>(options.downscale_factor))
      .maxNumberOfSymbols(static_cast<uint8_t>(options.max_symbols));
  return Status::kOk;
}

}
