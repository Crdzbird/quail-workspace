/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/rs_decoder.h"

#include <gtest/gtest.h>

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <random>
#include <set>
#include <vector>

#include "encoder/reed_solomon.h"
#include "test_support.h"

namespace quail::test {
namespace {

std::vector<uint8_t> Codeword(std::mt19937_64& rng, int data, int ecc) {
  std::vector<uint8_t> block(static_cast<std::size_t>(data));
  for (auto& b : block) {
    b = static_cast<uint8_t>(rng() % 256);
  }
  const auto parity =
      encoder::Remainder(block, encoder::GeneratorPolynomial(ecc));
  block.insert(block.end(), parity.begin(), parity.end());
  return block;
}

TEST(RsDecoder, CorrectsErrorsAndErasuresUpToTheBound) {
  std::mt19937_64 rng(Seed(0x7351));
  int cases = 0;
  for (const int ecc : {7, 10, 18, 22, 28, 30}) {
    for (int trial = 0; trial < Iterations(150); ++trial) {
      const int data = 1 + static_cast<int>(rng() % 120);
      const auto original = Codeword(rng, data, ecc);
      const int n = static_cast<int>(original.size());
      const int erasures =
          static_cast<int>(rng() % static_cast<uint64_t>(ecc + 1));
      const int errors = (ecc - erasures) / 2;
      std::set<int> positions;
      while (static_cast<int>(positions.size()) < erasures + errors) {
        positions.insert(static_cast<int>(rng() % static_cast<uint64_t>(n)));
      }
      std::vector<int> erased(positions.begin(),
                              std::next(positions.begin(), erasures));
      auto damaged = original;
      for (const int p : positions) {
        damaged[static_cast<std::size_t>(p)] ^=
            static_cast<uint8_t>(1 + (rng() % 255));
      }
      const int fixed = reader::RsCorrect(damaged, ecc, erased);
      ASSERT_GE(fixed, 0) << ecc << " " << erasures << " " << errors;
      ASSERT_EQ(damaged, original);
      ++cases;
    }
  }
  EXPECT_GE(cases, 6 * 150);
}

TEST(RsDecoder, RejectsTooManyErrors) {
  std::mt19937_64 rng(Seed(0x7352));
  int rejected = 0;
  int miscorrected = 0;
  for (int trial = 0; trial < 500; ++trial) {
    const int ecc = 10;
    const auto original = Codeword(rng, 30, ecc);
    auto damaged = original;
    std::set<int> positions;
    while (positions.size() < 9) {
      positions.insert(static_cast<int>(rng() % original.size()));
    }
    for (const int p : positions) {
      damaged[static_cast<std::size_t>(p)] ^=
          static_cast<uint8_t>(1 + (rng() % 255));
    }
    const int fixed = reader::RsCorrect(damaged, ecc, {});
    rejected += fixed < 0 ? 1 : 0;
    miscorrected +=
        fixed >= 0 && damaged == original ? 0 : (fixed >= 0 ? 1 : 0);
  }
  EXPECT_GT(rejected, 490);
  EXPECT_EQ(miscorrected + rejected, 500);
  std::vector<uint8_t> clean = Codeword(rng, 5, 4);
  EXPECT_EQ(reader::RsCorrect(clean, 4, {}), 0);
  EXPECT_EQ(reader::RsCorrect(clean, 0, {}), -1);
  const std::vector<int> outside = {99};
  EXPECT_EQ(reader::RsCorrect(clean, 4, outside), -1);
}

}
}
