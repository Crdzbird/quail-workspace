/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/payload_parser.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "encoder/tables.h"
#include "encoder/types.h"
#include "encoder/utf8.h"

namespace quail::reader {
namespace {

constexpr std::string_view kAlphanumeric =
    "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:";

constexpr std::array<int, 4> kDigitBits = {0, 4, 7, 10};

constexpr std::array<uint32_t, 4> kDigitLimit = {1, 10, 100, 1000};

class Bits {
 public:
  explicit Bits(std::span<const uint8_t> data) : data_(data) {}
  [[nodiscard]] std::size_t Left() const { return (data_.size() * 8) - at_; }
  bool Read(int count, uint32_t& out) {
    if (count < 0 || static_cast<std::size_t>(count) > Left()) {
      return false;
    }
    out = 0;
    for (int i = 0; i < count; ++i, ++at_) {
      const uint8_t byte = data_[at_ / 8];
      out = (out << 1U) | ((uint32_t{byte} >> (7U - (at_ % 8))) & 1U);
    }
    return true;
  }

 private:
  std::span<const uint8_t> data_;
  std::size_t at_ = 0;
};

bool Digits(Bits& b, uint32_t count, std::vector<uint8_t>& out) {
  while (count > 0) {
    const uint32_t take = count >= 3 ? 3 : count;
    uint32_t v = 0;
    if (!b.Read(kDigitBits.at(take), v) || v >= kDigitLimit.at(take)) {
      return false;
    }
    for (uint32_t d = take; d-- > 0;) {
      uint32_t div = 1;
      for (uint32_t k = 0; k < d; ++k) {
        div *= 10;
      }
      out.push_back(static_cast<uint8_t>('0' + ((v / div) % 10)));
    }
    count -= take;
  }
  return true;
}

bool Alphanumerics(Bits& b, uint32_t count, std::vector<uint8_t>& out) {
  while (count > 0) {
    uint32_t v = 0;
    if (count >= 2) {
      if (!b.Read(11, v) || v >= 45U * 45U) {
        return false;
      }
      out.push_back(static_cast<uint8_t>(kAlphanumeric[v / 45]));
      out.push_back(static_cast<uint8_t>(kAlphanumeric[v % 45]));
      count -= 2;
      continue;
    }
    if (!b.Read(6, v) || v >= 45) {
      return false;
    }
    out.push_back(static_cast<uint8_t>(kAlphanumeric[v]));
    count -= 1;
  }
  return true;
}

bool Kanji(Bits& b, uint32_t count, std::vector<uint8_t>& out) {
  for (uint32_t i = 0; i < count; ++i) {
    uint32_t v = 0;
    if (!b.Read(13, v)) {
      return false;
    }
    uint32_t sjis = ((v / 0xC0) << 8U) | (v % 0xC0);
    sjis += sjis < 0x1F00 ? 0x8140 : 0xC140;
    out.push_back(static_cast<uint8_t>(sjis >> 8U));
    out.push_back(static_cast<uint8_t>(sjis & 0xFFU));
  }
  return true;
}

bool Eci(Bits& b, int& out) {
  uint32_t first = 0;
  if (!b.Read(8, first)) {
    return false;
  }
  uint32_t rest = 0;
  if ((first & 0x80U) == 0) {
    out = static_cast<int>(first);
    return true;
  }
  if ((first & 0xC0U) == 0x80U && b.Read(8, rest)) {
    out = static_cast<int>(((first & 0x3FU) << 8U) | rest);
    return true;
  }
  if ((first & 0xE0U) == 0xC0U && b.Read(16, rest)) {
    out = static_cast<int>(((first & 0x1FU) << 16U) | rest);
    return true;
  }
  return false;
}

}

bool ParsePayload(std::span<const uint8_t> data, int version, Payload& out) {
  out = Payload{};
  Bits b(data);
  while (b.Left() >= 4) {
    uint32_t mode = 0;
    b.Read(4, mode);
    uint32_t count = 0;
    const auto bits = [&](encoder::Mode m) {
      return b.Read(encoder::CharCountBits(m, version), count);
    };
    bool ok = true;
    switch (mode) {
      case 0:
        return true;
      case 1:
        ok = bits(encoder::Mode::kNumeric) && Digits(b, count, out.bytes);
        break;
      case 2:
        ok = bits(encoder::Mode::kAlphanumeric) &&
             Alphanumerics(b, count, out.bytes);
        break;
      case 4:
        ok = bits(encoder::Mode::kByte);
        for (uint32_t i = 0; ok && i < count; ++i) {
          uint32_t v = 0;
          ok = b.Read(8, v);
          out.bytes.push_back(static_cast<uint8_t>(v));
        }
        break;
      case 8:
        out.kanji = true;
        ok = bits(encoder::Mode::kKanji) && Kanji(b, count, out.bytes);
        break;
      case 7: {
        int eci = 0;
        ok = Eci(b, eci);
        out.eci = out.eci < 0 ? eci : out.eci;
        break;
      }
      case 3: {
        uint32_t index = 0;
        uint32_t size = 0;
        uint32_t parity = 0;
        ok = b.Read(4, index) && b.Read(4, size) && b.Read(8, parity);
        out.sequence_index = static_cast<int>(index);
        out.sequence_size = static_cast<int>(size) + 1;
        out.sequence_parity = static_cast<int>(parity);
        break;
      }
      case 5:
        out.gs1 = true;
        break;
      case 9: {
        uint32_t indicator = 0;
        ok = b.Read(8, indicator);
        break;
      }
      default:
        return false;
    }
    if (!ok) {
      return false;
    }
  }
  return true;
}

bool PayloadText(const Payload& p, std::string& text) {
  text.clear();
  std::vector<encoder::CodePoint> points;
  const bool utf8 = encoder::DecodeUtf8(p.bytes, points);
  if (p.kanji || (p.eci >= 0 && p.eci != 26 && p.eci != 3)) {
    return false;
  }
  if (p.eci == 26 || (p.eci < 0 && utf8)) {
    text.assign(p.bytes.begin(), p.bytes.end());
    return p.eci == 26 ? utf8 : true;
  }
  for (const uint8_t c : p.bytes) {
    if (c < 0x80) {
      text.push_back(static_cast<char>(c));
      continue;
    }
    text.push_back(static_cast<char>(0xC0U | (uint32_t{c} >> 6U)));
    text.push_back(static_cast<char>(0x80U | (uint32_t{c} & 0x3FU)));
  }
  return true;
}

}
