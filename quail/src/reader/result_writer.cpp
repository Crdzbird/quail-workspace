/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/result_writer.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "Barcode.h"
#include "BarcodeFormat.h"
#include "reader/frame.h"
#include "reader/symbol.h"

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

void WriteOne(Writer& w, const Symbol& s, const Frame& frame) {
  for (const int32_t v :
       {s.error, s.version, s.ecc, s.mask, s.uec, s.orientation}) {
    w.I32(v);
  }
  w.U32(s.flags);
  for (const int32_t v : {s.content_type, s.sequence_size, s.sequence_index}) {
    w.I32(v);
  }
  for (const Point& corner : s.corners) {
    const Point p = ToSource(frame, corner);
    w.I32(p.x);
    w.I32(p.y);
  }
  w.Text(s.format);
  w.Text(s.symbology);
  w.Text(s.sequence_id);
  w.Text(s.text);
  w.Bytes(s.bytes.data(), s.bytes.size());
  w.Bytes(s.bytes_eci.data(), s.bytes_eci.size());
  w.Text(s.error_message);
}

}

Symbol FromBarcode(const ZXing::Barcode& b) {
  Symbol s;
  s.error = static_cast<int32_t>(b.error().type());
  s.version = ToInt(b.extra(ZXing::BarcodeExtra::Version));
  s.ecc = EccIndex(b.extra(ZXing::BarcodeExtra::ECLevel));
  s.mask = ToInt(b.extra(ZXing::BarcodeExtra::DataMask));
  s.uec = UecPerMille(b.extra(ZXing::BarcodeExtra::UEC));
  s.orientation = b.orientation();
  s.flags = (b.isMirrored() ? 1U : 0U) | (b.isInverted() ? 2U : 0U) |
            (b.hasECI() ? 4U : 0U) | (b.readerInit() ? 8U : 0U);
  s.content_type = static_cast<int32_t>(b.contentType());
  s.sequence_size = b.sequenceSize();
  s.sequence_index = b.sequenceIndex();
  std::ranges::transform(b.position(), s.corners.begin(), [](const auto& c) {
    return Point{.x = c.x, .y = c.y};
  });
  s.format = std::string(ZXing::Name(b.format()));
  s.symbology = b.symbologyIdentifier();
  s.sequence_id = b.sequenceId();
  s.text = b.text();
  s.bytes = b.bytes();
  s.bytes_eci = b.bytesECI();
  s.error_message = b.error().msg();
  return s;
}

std::vector<uint8_t> WriteSymbols(const std::vector<Symbol>& symbols,
                                  const Frame& frame) {
  Writer w;
  w.U32(kResultMagic);
  w.U32(static_cast<uint32_t>(symbols.size()));
  for (const auto& symbol : symbols) {
    WriteOne(w, symbol, frame);
  }
  return w.Take();
}

}
