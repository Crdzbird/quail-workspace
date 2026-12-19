/* SPDX-License-Identifier: Apache-2.0 */
#include "encoder/penalty.h"

#include <gtest/gtest.h>

#include <array>
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <limits>
#include <random>
#include <vector>

#include "encoder/symbol_matrix.h"
#include "encoder/tables.h"
#include "test_support.h"

namespace quail::encoder {
namespace {

/// The scoring written run by run, as ADR 0005 rule 5 states it: the oracle
/// for the bit-parallel one in the core.
constexpr int kOutside = std::numeric_limits<int>::max() / 8;
constexpr std::size_t kMaxRuns = 178;

struct Runs {
  std::array<int, kMaxRuns> length{};
  std::array<bool, kMaxRuns> dark{};
  std::size_t count = 0;
};

void Collect(const uint8_t* line, std::size_t stride, int size, Runs& runs) {
  runs.count = 0;
  for (int i = 0; i < size; ++i) {
    const bool dark = line[static_cast<std::size_t>(i) * stride] != 0;
    if (runs.count > 0 && runs.dark.at(runs.count - 1) == dark) {
      ++runs.length.at(runs.count - 1);
      continue;
    }
    runs.dark.at(runs.count) = dark;
    runs.length.at(runs.count) = 1;
    ++runs.count;
  }
}

int LightBefore(const Runs& runs, std::size_t k) {
  return k <= 1 ? kOutside : runs.length.at(k - 1);
}

int LightAfter(const Runs& runs, std::size_t k) {
  return k + 5 >= runs.count - 1 ? kOutside : runs.length.at(k + 5);
}

int LinePenalty(const Runs& runs) {
  int score = 0;
  for (std::size_t k = 0; k < runs.count; ++k) {
    if (runs.length.at(k) >= 5) {
      score += 3 + (runs.length.at(k) - 5);
    }
  }
  for (std::size_t k = 0; k + 4 < runs.count; ++k) {
    const int n = runs.length.at(k);
    const bool core = runs.dark.at(k) && runs.length.at(k + 1) == n &&
                      runs.length.at(k + 2) == 3 * n &&
                      runs.length.at(k + 3) == n && runs.length.at(k + 4) == n;
    if (core &&
        (LightBefore(runs, k) >= 4 * n || LightAfter(runs, k) >= 4 * n)) {
      score += 40;
    }
  }
  return score;
}

int Penalty(const Matrix& matrix) {
  const int size = matrix.size();
  const auto stride = static_cast<std::size_t>(size);
  const uint8_t* m = matrix.modules().data();
  std::array<uint8_t, kMaxRuns * kMaxRuns> columns{};
  for (std::size_t y = 0; y < stride; ++y) {
    for (std::size_t x = 0; x < stride; ++x) {
      columns.at((x * stride) + y) = m[(y * stride) + x];
    }
  }
  Runs runs;
  int score = 0;
  for (std::size_t line = 0; line < stride; ++line) {
    Collect(m + (line * stride), 1, size, runs);
    score += LinePenalty(runs);
    Collect(columns.data() + (line * stride), 1, size, runs);
    score += LinePenalty(runs);
  }
  int dark = 0;
  for (std::size_t y = 0; y < stride; ++y) {
    const uint8_t* row = m + (y * stride);
    for (std::size_t x = 0; x < stride; ++x) {
      dark += row[x];
    }
    if (y + 1 == stride) {
      continue;
    }
    const uint8_t* next = row + stride;
    for (std::size_t x = 0; x + 1 < stride; ++x) {
      const uint8_t c = row[x];
      if (row[x + 1] == c && next[x] == c && next[x + 1] == c) {
        score += 3;
      }
    }
  }
  const int total = size * size;
  score += 10 * (std::abs((20 * dark) - (10 * total)) / total);
  return score;
}

std::array<int, 8> Expected(Matrix matrix, EccLevel ecc) {
  std::array<int, 8> out{};
  for (int mask = 0; mask < 8; ++mask) {
    matrix.ApplyMask(mask);
    matrix.DrawFormat(ecc, mask);
    out.at(static_cast<std::size_t>(mask)) = Penalty(matrix);
    matrix.ApplyMask(mask);
  }
  return out;
}

/// Codewords made of runs of equal bits, so wide patterns turn up too.
std::vector<uint8_t> RunCodewords(std::mt19937_64& rng, std::size_t bytes,
                                  unsigned longest) {
  std::vector<uint8_t> out(bytes, 0);
  bool dark = false;
  for (std::size_t bit = 0; bit < bytes * 8; dark = !dark) {
    for (unsigned n = 1 + (rng() % longest); n > 0 && bit < bytes * 8; --n) {
      out[bit / 8] |= static_cast<uint8_t>((dark ? 1U : 0U) << (7U - bit % 8));
      ++bit;
    }
  }
  return out;
}

TEST(Penalty, EqualsTheRunByRunScoreAtEveryVersionLevelAndMask) {
  std::mt19937_64 rng(test::Seed(0x50454EULL));
  for (int version = kMinVersion; version <= kMaxVersion; ++version) {
    for (const unsigned longest : {1U, 2U, 4U, 9U, 40U}) {
      Matrix matrix(version);
      matrix.PlaceCodewords(RunCodewords(
          rng, static_cast<std::size_t>(NumRawDataModules(version) / 8),
          longest));
      const auto ecc = static_cast<EccLevel>(rng() % 4);
      EXPECT_EQ(MaskPenalties(matrix, ecc), Expected(matrix, ecc))
          << "version " << version << " runs up to " << longest;
    }
  }
}

/// Columns of wide finder-like patterns at every offset, which random
/// codewords rarely give: the codewords are built from the unmasked image.
TEST(Penalty, FindsWidePatternsAtEveryOffset) {
  for (const int version : {1, 7, 12, 25, 40}) {
    const int size = SymbolSize(version);
    for (int unit = 1; unit <= 5; ++unit) {
      for (int offset = 0; offset < size; ++offset) {
        std::vector<uint8_t> bytes(
            static_cast<std::size_t>(NumRawDataModules(version) / 8), 0);
        const Matrix blank(version);
        std::size_t bit = 0;
        for (int right = size - 1; right >= 1; right -= 2) {
          right = right == 6 ? 5 : right;
          const bool upward = ((static_cast<unsigned>(right) + 1U) & 2U) == 0U;
          for (int step = 0; step < 2 * size; ++step) {
            const int y = upward ? size - 1 - (step / 2) : step / 2;
            const int x = right - (step % 2);
            if (blank.function(x, y) || bit >= bytes.size() * 8) {
              continue;
            }
            const int at = (y - offset) / unit;
            const bool dark = y >= offset && at < 7 && at != 1 && at != 5;
            bytes[bit / 8] |=
                static_cast<uint8_t>((dark ? 1U : 0U) << (7U - bit % 8));
            ++bit;
          }
        }
        Matrix matrix(version);
        matrix.PlaceCodewords(bytes);
        matrix.ApplyMask(unit % 8);
        EXPECT_EQ(MaskPenalties(matrix, EccLevel::kHigh),
                  Expected(matrix, EccLevel::kHigh))
            << "version " << version << " unit " << unit << " at " << offset;
      }
    }
  }
}

}
}
