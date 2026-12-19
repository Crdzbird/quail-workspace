/* SPDX-License-Identifier: Apache-2.0 */
#include "segments.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <string_view>
#include <utility>

#include "tables.h"

namespace quail::encoder {
namespace {

constexpr long long kMaxTotalBits = 1073741824;

constexpr std::string_view kAlphanumeric =
    "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:";

constexpr std::array<int8_t, 128> MakeAlphanumericIndex() {
  std::array<int8_t, 128> index{};
  index.fill(-1);
  for (std::size_t i = 0; i < kAlphanumeric.size(); ++i) {
    index.at(static_cast<std::size_t>(kAlphanumeric[i])) =
        static_cast<int8_t>(i);
  }
  return index;
}

constexpr std::array<int8_t, 128> kAlphanumericIndex = MakeAlphanumericIndex();

}

bool IsNumeric(uint32_t c) { return c >= '0' && c <= '9'; }

int AlphanumericIndex(uint32_t c) {
  return c < kAlphanumericIndex.size() ? kAlphanumericIndex.at(c) : -1;
}

Segment MakeNumeric(std::string_view digits) {
  Segment segment{
      .mode = Mode::kNumeric,
      .num_chars = static_cast<int>(digits.size()),
      .bits = {},
  };
  std::size_t i = 0;
  while (i < digits.size()) {
    const std::size_t take = digits.size() - i >= 3 ? 3 : digits.size() - i;
    uint32_t value = 0;
    for (std::size_t j = 0; j < take; ++j) {
      value = (value * 10U) + static_cast<uint32_t>(digits[i + j] - '0');
    }
    segment.bits.Append(value, (static_cast<int>(take) * 3) + 1);
    i += take;
  }
  return segment;
}

Segment MakeAlphanumeric(std::string_view text) {
  Segment segment{
      .mode = Mode::kAlphanumeric,
      .num_chars = static_cast<int>(text.size()),
      .bits = {},
  };
  std::size_t i = 0;
  for (; i + 1 < text.size(); i += 2) {
    const auto first =
        static_cast<uint32_t>(AlphanumericIndex(static_cast<uint8_t>(text[i])));
    const auto second = static_cast<uint32_t>(
        AlphanumericIndex(static_cast<uint8_t>(text[i + 1])));
    segment.bits.Append((first * 45U) + second, 11);
  }
  if (i < text.size()) {
    segment.bits.Append(
        static_cast<uint32_t>(AlphanumericIndex(static_cast<uint8_t>(text[i]))),
        6);
  }
  return segment;
}

Segment MakeBytes(std::span<const uint8_t> data) {
  Segment segment{
      .mode = Mode::kByte,
      .num_chars = static_cast<int>(data.size()),
      .bits = {},
  };
  segment.bits.AppendBytes(data);
  return segment;
}

Segment MakeEci(int assignment) {
  Segment segment{.mode = Mode::kEci, .num_chars = 0, .bits = {}};
  const auto value = static_cast<uint32_t>(assignment);
  if (assignment < 128) {
    segment.bits.Append(value, 8);
    return segment;
  }
  if (assignment < 16384) {
    segment.bits.Append(2, 2);
    segment.bits.Append(value, 14);
    return segment;
  }
  segment.bits.Append(6, 3);
  segment.bits.Append(value, 21);
  return segment;
}

bool MakeKanji(std::span<const uint8_t> sjis, Segment& out) {
  if (sjis.size() % 2 != 0) {
    return false;
  }
  Segment segment{
      .mode = Mode::kKanji,
      .num_chars = static_cast<int>(sjis.size() / 2),
      .bits = {},
  };
  for (std::size_t i = 0; i < sjis.size(); i += 2) {
    const auto code = (static_cast<uint32_t>(sjis[i]) << 8U) | sjis[i + 1];
    uint32_t base = 0;
    if (code >= 0x8140 && code <= 0x9FFC) {
      base = 0x8140;
    }
    if (code >= 0xE040 && code <= 0xEBBF) {
      base = 0xC140;
    }
    const uint8_t trail = sjis[i + 1];
    if (base == 0 || trail < 0x40 || trail > 0xFC || trail == 0x7F) {
      return false;
    }
    const uint32_t offset = code - base;
    segment.bits.Append(((offset >> 8U) * 0xC0U) + (offset & 0xFFU), 13);
  }
  out = std::move(segment);
  return true;
}

int SegmentsBitLength(std::span<const Segment> segments, int version) {
  long long total = 0;
  for (const Segment& segment : segments) {
    const int count_bits = CharCountBits(segment.mode, version);
    if (count_bits > 0 && (static_cast<uint32_t>(segment.num_chars) >>
                           static_cast<uint32_t>(count_bits)) != 0) {
      return -1;
    }
    total += 4 + count_bits + static_cast<long long>(segment.bits.size());
    if (total > kMaxTotalBits) {
      return -1;
    }
  }
  return static_cast<int>(total);
}

}
