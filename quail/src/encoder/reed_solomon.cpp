/* SPDX-License-Identifier: Apache-2.0 */
#include "reed_solomon.h"

#include <cstddef>
#include <cstdint>
#include <vector>

namespace quail::encoder {

uint8_t GfMultiply(uint8_t a, uint8_t b) {
  unsigned result = 0;
  for (int bit = 7; bit >= 0; --bit) {
    result = (result << 1U) ^ ((result >> 7U) * 0x11DU);
    result ^= ((static_cast<unsigned>(b) >> static_cast<unsigned>(bit)) & 1U) *
              static_cast<unsigned>(a);
  }
  return static_cast<uint8_t>(result);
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

std::vector<uint8_t> Remainder(std::span<const uint8_t> data,
                               std::span<const uint8_t> generator) {
  std::vector<uint8_t> result(generator.size(), 0);
  for (const uint8_t value : data) {
    const auto factor = static_cast<uint8_t>(value ^ result.front());
    result.erase(result.begin());
    result.push_back(0);
    for (std::size_t i = 0; i < result.size(); ++i) {
      result[i] ^= GfMultiply(generator[i], factor);
    }
  }
  return result;
}

}
