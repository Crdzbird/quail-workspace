/* SPDX-License-Identifier: Apache-2.0 */
#include "roles/roles.h"

#include <gtest/gtest.h>

#include <algorithm>
#include <array>
#include <cstddef>
#include <random>

#include "encoder/symbol_matrix.h"
#include "encoder/tables.h"

namespace quail::roles {
namespace {

TEST(Roles, FunctionModulesMatchTheEncoderForEveryVersion) {
  for (int v = 1; v <= 40; ++v) {
    const encoder::Matrix matrix(v);
    const auto info = Classify(v);
    const int s = matrix.size();
    for (int y = 0; y < s; ++y) {
      for (int x = 0; x < s; ++x) {
        ASSERT_EQ(IsFunction(info[static_cast<std::size_t>((y * s) + x)].role),
                  matrix.function(x, y))
            << "version " << v << " at " << x << "," << y;
      }
    }
  }
}

TEST(Roles, DataModulesCarryTheirInterleavedCodewordBit) {
  std::mt19937_64 rng(5);
  for (int v = 1; v <= 40; ++v) {
    std::vector<uint8_t> codewords(
        static_cast<std::size_t>(encoder::NumRawDataModules(v) / 8));
    for (auto& c : codewords) {
      c = static_cast<uint8_t>(rng());
    }
    encoder::Matrix matrix(v);
    matrix.PlaceCodewords(codewords);
    const auto info = Classify(v);
    const int s = matrix.size();
    int remainder = 0;
    for (int y = 0; y < s; ++y) {
      for (int x = 0; x < s; ++x) {
        const ModuleInfo& m = info[static_cast<std::size_t>((y * s) + x)];
        if (m.role != Role::kData) {
          continue;
        }
        if (m.codeword < 0) {
          ++remainder;
          continue;
        }
        const bool bit =
            ((codewords[static_cast<std::size_t>(m.codeword)] >> m.bit) & 1U) !=
            0;
        ASSERT_EQ(matrix.dark(x, y), bit) << "version " << v;
      }
    }
    EXPECT_EQ(remainder, encoder::NumRawDataModules(v) % 8);
  }
}

TEST(Roles, CountsPerRoleAndGroups) {
  for (int v : {1, 7, 40}) {
    const auto info = Classify(v);
    std::array<int, 10> counts{};
    int max_alignment_group = -1;
    for (const ModuleInfo& m : info) {
      ++counts.at(static_cast<std::size_t>(m.role));
      if (m.role == Role::kAlignmentBall) {
        max_alignment_group =
            std::max(max_alignment_group, static_cast<int>(m.group));
      }
    }
    EXPECT_EQ(counts[static_cast<int>(Role::kFinderBall)], 27);
    EXPECT_EQ(counts[static_cast<int>(Role::kFinderFrame)], 120);
    EXPECT_EQ(counts[static_cast<int>(Role::kSeparator)], 45);
    EXPECT_EQ(counts[static_cast<int>(Role::kFormat)], 30);
    EXPECT_EQ(counts[static_cast<int>(Role::kDarkModule)], 1);
    EXPECT_EQ(counts[static_cast<int>(Role::kVersion)], v >= 7 ? 36 : 0);
    const auto per_axis = encoder::AlignmentPositions(v).size();
    const int patterns =
        per_axis == 0 ? 0 : static_cast<int>((per_axis * per_axis) - 3);
    EXPECT_EQ(counts[static_cast<int>(Role::kAlignmentBall)], patterns);
    EXPECT_EQ(max_alignment_group, patterns - 1);
  }
}

}
}
