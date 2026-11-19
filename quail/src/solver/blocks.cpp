/* SPDX-License-Identifier: Apache-2.0 */
#include "solver/blocks.h"

#include <cstddef>
#include <cstdint>
#include <vector>

#include "encoder/tables.h"

namespace quail::solver {

std::vector<int16_t> CodewordBlocks(int version, encoder::EccLevel ecc) {
  const auto blocks =
      static_cast<std::size_t>(encoder::NumBlocks(ecc, version));
  const auto ecc_len =
      static_cast<std::size_t>(encoder::EccCodewordsPerBlock(ecc, version));
  const auto raw =
      static_cast<std::size_t>(encoder::NumRawDataModules(version) / 8);
  const std::size_t short_blocks = blocks - (raw % blocks);
  const std::size_t short_data = (raw / blocks) - ecc_len;
  std::vector<int16_t> out;
  out.reserve(raw);
  for (std::size_t column = 0; column <= short_data; ++column) {
    for (std::size_t b = 0; b < blocks; ++b) {
      const std::size_t length = short_data + (b < short_blocks ? 0 : 1);
      if (column < length) {
        out.push_back(static_cast<int16_t>(b));
      }
    }
  }
  for (std::size_t column = 0; column < ecc_len; ++column) {
    for (std::size_t b = 0; b < blocks; ++b) {
      out.push_back(static_cast<int16_t>(b));
    }
  }
  return out;
}

int BlockCapacity(int version, encoder::EccLevel ecc) {
  return encoder::EccCodewordsPerBlock(ecc, version) / 2;
}

}
