/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/result_writer.h"

#include <cstdint>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "Barcode.h"
#include "BarcodeFormat.h"
#include "reader/frame.h"

namespace quail::reader {
namespace {

class Writer {
 public:
  void U32(uint32_t v) {
    for (int i = 0; i < 4; ++i) {
      bytes_.push_back(
          static_cast<uint8_t>(v >> (8U * static_cast<uint32_t>(i))));
    }
  }
  void I32(int32_t v) { U32(static_cast<uint32_t>(v)); }
  void Bytes(const uint8_t* data, std::size_t size) {
    U32(static_cast<uint32_t>(size));
    bytes_.insert(bytes_.end(), data, data + size);
  }
  void Text(std::string_view text) {
    U32(static_cast<uint32_t>(text.size()));
    for (const char c : text) {
      bytes_.push_back(static_cast<uint8_t>(c));
    }
  }
  std::vector<uint8_t> Take() { return std::move(bytes_); }

 private:
  std::vector<uint8_t> bytes_;
};

std::string_view Unquote(std::string_view text) {
  if (text.size() >= 2 && text.front() == '"' && text.back() == '"') {
    return text.substr(1, text.size() - 2);
  }
  return text;
}

int32_t ToInt(std::string_view text) {
  text = Unquote(text);
  if (text.empty() || text.size() > 6) {
    return -1;
  }
  int32_t value = 0;
  for (const char c : text) {
    if (c < '0' || c > '9') {
      return -1;
    }
    value = (value * 10) + (c - '0');
  }
  return value;
}

int32_t EccIndex(std::string_view level) {
  level = Unquote(level);
  constexpr std::string_view kLevels = "LMQH";
  const auto at =
      level.size() == 1 ? kLevels.find(level[0]) : std::string_view::npos;
  return at == std::string_view::npos ? -1 : static_cast<int32_t>(at);
}

int32_t UecPerMille(std::string_view text) {
  text = Unquote(text);
  const auto dot = text.find('.');
  const int32_t whole = ToInt(text.substr(0, dot));
  if (whole < 0 || whole > 1) {
    return -1;
  }
  int32_t fraction = 0;
  int32_t scale = 100;
  if (dot != std::string_view::npos) {
    for (const char c : text.substr(dot + 1)) {
      if (c < '0' || c > '9') {
        return -1;
      }
      fraction += (c - '0') * scale;
      scale /= 10;
    }
  }
  const int32_t value = (whole * 1000) + fraction;
  return value > 1000 ? -1 : value;
}

void WriteOne(Writer& w, const ZXing::Barcode& b, const Frame& frame) {
  const auto& error = b.error();
  w.I32(static_cast<int32_t>(error.type()));
  w.I32(ToInt(b.extra(ZXing::BarcodeExtra::Version)));
  w.I32(EccIndex(b.extra(ZXing::BarcodeExtra::ECLevel)));
  w.I32(ToInt(b.extra(ZXing::BarcodeExtra::DataMask)));
  w.I32(UecPerMille(b.extra(ZXing::BarcodeExtra::UEC)));
  w.I32(b.orientation());
  const uint32_t flags = (b.isMirrored() ? 1U : 0U) |
                         (b.isInverted() ? 2U : 0U) | (b.hasECI() ? 4U : 0U) |
                         (b.readerInit() ? 8U : 0U);
  w.U32(flags);
  w.I32(static_cast<int32_t>(b.contentType()));
  w.I32(b.sequenceSize());
  w.I32(b.sequenceIndex());
  for (const auto& corner : b.position()) {
    const Point p = ToSource(frame, {.x = corner.x, .y = corner.y});
    w.I32(p.x);
    w.I32(p.y);
  }
  w.Text(ZXing::Name(b.format()));
  w.Text(b.symbologyIdentifier());
  w.Text(b.sequenceId());
  w.Text(b.text());
  const auto& raw = b.bytes();
  w.Bytes(raw.data(), raw.size());
  const auto eci = b.bytesECI();
  w.Bytes(eci.data(), eci.size());
  w.Text(error.msg());
}

}

std::vector<uint8_t> WriteResults(const ZXing::Barcodes& barcodes,
                                  const Frame& frame) {
  Writer w;
  w.U32(kResultMagic);
  w.U32(static_cast<uint32_t>(barcodes.size()));
  for (const auto& barcode : barcodes) {
    WriteOne(w, barcode, frame);
  }
  return w.Take();
}

}
