/* SPDX-License-Identifier: Apache-2.0 */
#include "penalty.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <limits>

namespace quail::encoder {
namespace {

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

}
