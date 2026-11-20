/* SPDX-License-Identifier: Apache-2.0 */
#include "outlines.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

namespace quail::test {
namespace {

constexpr std::array<int32_t, 96> kHeart = {
    32768, 17328, 32841, 16621, 33336, 14640, 34604, 11779, 36864, 8607,  40160,
    5755,  44353, 3798,  49131, 3152,  54051, 4016,  58608, 6354,  62299, 9937,
    64702, 14408, 65536, 19376, 64702, 24493, 62299, 29511, 58608, 34300, 54051,
    38832, 49131, 43136, 44353, 47242, 40160, 51134, 36864, 54721, 34604, 57839,
    33336, 60281, 32841, 61845, 32768, 62384, 32695, 61845, 32200, 60281, 30932,
    57839, 28672, 54721, 25376, 51134, 21183, 47242, 16405, 43136, 11485, 38832,
    6928,  34300, 3237,  29511, 834,   24493, 0,     19376, 834,   14408, 3237,
    9937,  6928,  6354,  11485, 4016,  16405, 3152,  21183, 3798,  25376, 5755,
    28672, 8607,  30932, 11779, 32200, 14640, 32695, 16621,
};

constexpr std::array<int32_t, 20> kStar = {
    32768, 1604,  43906, 20727, 65536, 25411, 50790, 41914, 53020, 63932,
    32768, 55008, 12516, 63932, 14746, 41914, 0,     25411, 21630, 20727,
};

constexpr std::array<int32_t, 56> kShield = {
    1855,  3710,  32768, 0,     63681, 3710,  63681, 37714, 63417, 41346,
    62628, 44915, 61328, 48361, 59540, 51625, 57293, 54651, 54627, 57387,
    51587, 59787, 48225, 61809, 44598, 63418, 40769, 64588, 36803, 65298,
    32768, 65536, 28733, 65298, 24767, 64588, 20938, 63418, 17311, 61809,
    13949, 59787, 10909, 57387, 8243,  54651, 5996,  51625, 4208,  48361,
    2908,  44915, 2119,  41346, 1855,  37714,
};

constexpr std::array<int32_t, 62> kSpeechBubble = {
    0,     13107, 447,   9715,  1756,  6554,  3839,  3839,  6554,  1756,  9715,
    447,   13107, 0,     52429, 0,     55821, 447,   58982, 1756,  61697, 3839,
    63780, 6554,  65089, 9715,  65536, 13107, 65536, 39322, 65089, 42714, 63780,
    45875, 61697, 48590, 58982, 50673, 55821, 51982, 52429, 52429, 29491, 52429,
    11796, 65536, 18350, 52429, 13107, 52429, 9715,  51982, 6554,  50673, 3839,
    48590, 1756,  45875, 447,   42714, 0,     39322,
};

constexpr std::array<int32_t, 12> kHexagon = {
    32768, 0,     61146, 16384, 61146, 49152,
    32768, 65536, 4390,  49152, 4390,  16384,
};

template <std::size_t N>
std::vector<int32_t> ToVector(const std::array<int32_t, N>& a) {
  return {a.begin(), a.end()};
}

}

std::vector<int32_t> OutlinePoints(const std::string& name) {
  if (name == "heart") {
    return ToVector(kHeart);
  }
  if (name == "star") {
    return ToVector(kStar);
  }
  if (name == "shield") {
    return ToVector(kShield);
  }
  if (name == "speech-bubble") {
    return ToVector(kSpeechBubble);
  }
  return ToVector(kHexagon);
}

std::vector<int32_t> RandomOutline(uint32_t seed, int vertices) {
  constexpr std::array<int32_t, 16> kCos = {
      65536,  60547,  46341,  25080,  0, -25080, -46341, -60547,
      -65536, -60547, -46341, -25080, 0, 25080,  46341,  60547};
  std::vector<int32_t> out;
  uint32_t h = seed * 2654435761U;
  for (int i = 0; i < vertices; ++i) {
    h ^= h << 13U;
    h ^= h >> 17U;
    h ^= h << 5U;
    const int64_t r = 20000 + static_cast<int64_t>(h % 12768U);
    const int step = (i * 16) / vertices;
    const int64_t c = kCos.at(static_cast<std::size_t>(step));
    const int64_t s = kCos.at(static_cast<std::size_t>((step + 12) % 16));
    out.push_back(static_cast<int32_t>(32768 + ((r * c) / 65536)));
    out.push_back(static_cast<int32_t>(32768 + ((r * s) / 65536)));
  }
  return out;
}

}
