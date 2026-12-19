/* SPDX-License-Identifier: Apache-2.0 */
#include "reed_solomon.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <vector>

namespace quail::encoder {
namespace {

/// Powers and logarithms of the generator 2 of GF(256) modulo 0x11D. The
/// powers run twice, so the sum of two logarithms needs no reduction.
struct FieldTables {
  std::array<uint8_t, 510> power{};
  std::array<uint8_t, 256> log{};
};

constexpr FieldTables MakeTables() {
  FieldTables t;
  unsigned x = 1;
  for (std::size_t i = 0; i < 255; ++i) {
    t.power.at(i) = static_cast<uint8_t>(x);
    t.power.at(i + 255) = static_cast<uint8_t>(x);
    t.log.at(x) = static_cast<uint8_t>(i);
    x = (x << 1U) ^ ((x >> 7U) * 0x11DU);
  }
  return t;
}

constexpr FieldTables kField = MakeTables();

}

uint8_t GfMultiply(uint8_t a, uint8_t b) {
  if (a == 0 || b == 0) {
    return 0;
  }
  return kField.power[static_cast<std::size_t>(kField.log[a]) + kField.log[b]];
}

std::vector<uint8_t> GeneratorPolynomial(int degree) {
  const auto size = static_cast<std::size_t>(degree);
  std::vector<uint8_t> result(size, 0);
  result[size - 1] = 1;
  uint8_t root = 1;
  for (int i = 0; i < degree; ++i) {
    for (std::size_t j = 0; j < size; ++j) {
      result[j] = GfMultiply(result[j], root);
      if (j + 1 < size) {
        result[j] ^= result[j + 1];
      }
    }
    root = GfMultiply(root, 0x02);
  }
  return result;
}

BlockDivider::BlockDivider(std::span<const uint8_t> generator)
    : degree_(generator.size()) {
  for (std::size_t v = 1; v < 16; ++v) {
    for (std::size_t i = 0; i < degree_; ++i) {
      const auto value = static_cast<uint8_t>(v);
      low_.at(v).at(i) = GfMultiply(generator[i], value);
      high_.at(v).at(i) =
          GfMultiply(generator[i], static_cast<uint8_t>(v << 4U));
    }
  }
}

std::vector<uint8_t> BlockDivider::Remainder(
    std::span<const uint8_t> data) const {
  std::array<uint8_t, kMaxDegree + 1> state{};
  for (const uint8_t value : data) {
    const unsigned factor = static_cast<unsigned>(value) ^ state[0];
    const auto& low = low_[factor & 0xFU];
    const auto& high = high_[factor >> 4U];
    for (std::size_t i = 0; i < kMaxDegree; ++i) {
      state[i] =
          static_cast<uint8_t>(unsigned{state[i + 1]} ^ low[i] ^ high[i]);
    }
  }
  return {state.begin(), state.begin() + static_cast<long>(degree_)};
}

std::vector<uint8_t> Remainder(std::span<const uint8_t> data,
                               std::span<const uint8_t> generator) {
  return BlockDivider(generator).Remainder(data);
}

}
