/* SPDX-License-Identifier: Apache-2.0 */
#include "utf8.h"

#include <array>
#include <cstddef>
#include <cstdint>

namespace quail::encoder {
namespace {

int SequenceLength(uint8_t lead) {
  if (lead < 0x80) {
    return 1;
  }
  if (lead >= 0xC2 && lead <= 0xDF) {
    return 2;
  }
  if (lead >= 0xE0 && lead <= 0xEF) {
    return 3;
  }
  if (lead >= 0xF0 && lead <= 0xF4) {
    return 4;
  }
  return 0;
}

bool ValidSecondByte(uint8_t lead, uint8_t second) {
  if (lead == 0xE0) {
    return second >= 0xA0 && second <= 0xBF;
  }
  if (lead == 0xED) {
    return second >= 0x80 && second <= 0x9F;
  }
  if (lead == 0xF0) {
    return second >= 0x90 && second <= 0xBF;
  }
  if (lead == 0xF4) {
    return second >= 0x80 && second <= 0x8F;
  }
  return second >= 0x80 && second <= 0xBF;
}

}

bool DecodeUtf8(std::span<const uint8_t> bytes, std::vector<CodePoint>& out) {
  out.clear();
  out.reserve(bytes.size());
  std::size_t i = 0;
  while (i < bytes.size()) {
    const uint8_t lead = bytes[i];
    const int length = SequenceLength(lead);
    if (length == 0 || i + static_cast<std::size_t>(length) > bytes.size()) {
      return false;
    }
    if (length == 1) {
      out.push_back({.value = lead, .length = 1});
      ++i;
      continue;
    }
    if (!ValidSecondByte(lead, bytes[i + 1])) {
      return false;
    }
    constexpr std::array<uint32_t, 5> kLeadMask = {0, 0, 0x1F, 0x0F, 0x07};
    uint32_t value = lead & kLeadMask.at(static_cast<std::size_t>(length));
    for (int j = 1; j < length; ++j) {
      const uint8_t next = bytes[i + static_cast<std::size_t>(j)];
      if ((next & 0xC0U) != 0x80U) {
        return false;
      }
      value = (value << 6U) | (next & 0x3FU);
    }
    out.push_back({.value = value, .length = length});
    i += static_cast<std::size_t>(length);
  }
  return true;
}

}
