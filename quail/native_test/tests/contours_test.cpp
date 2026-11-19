/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/contours.h"

#include <gtest/gtest.h>

#include <cstddef>
#include <cstdint>
#include <random>

namespace quail::geometry {
namespace {

int64_t SignedArea(const std::vector<GridPoint>& loop) {
  int64_t twice = 0;
  for (std::size_t i = 0; i < loop.size(); ++i) {
    const GridPoint& a = loop[i];
    const GridPoint& b = loop[(i + 1) % loop.size()];
    twice +=
        (static_cast<int64_t>(a.x) * b.y) - (static_cast<int64_t>(b.x) * a.y);
  }
  return twice / 2;
}

std::vector<uint8_t> Mask(const std::vector<std::string>& rows) {
  std::vector<uint8_t> mask;
  for (const auto& row : rows) {
    for (const char c : row) {
      mask.push_back(c == '#' ? 1 : 0);
    }
  }
  return mask;
}

TEST(Contours, SingleCellIsOneClockwiseSquare) {
  const auto loops = TraceLoops(Mask({"#"}), 1, 1);
  ASSERT_EQ(loops.size(), 1U);
  EXPECT_EQ(loops[0].size(), 4U);
  EXPECT_EQ(SignedArea(loops[0]), 1);
}

TEST(Contours, RingHasAnOuterLoopAndAHole) {
  const auto loops = TraceLoops(Mask({"###", "#.#", "###"}), 3, 3);
  ASSERT_EQ(loops.size(), 2U);
  EXPECT_EQ(SignedArea(loops[0]) + SignedArea(loops[1]), 8);
  EXPECT_TRUE((SignedArea(loops[0]) == 9 && SignedArea(loops[1]) == -1) ||
              (SignedArea(loops[0]) == -1 && SignedArea(loops[1]) == 9));
}

TEST(Contours, DiagonalNeighboursStaySeparate) {
  const auto loops = TraceLoops(Mask({"#.", ".#"}), 2, 2);
  ASSERT_EQ(loops.size(), 2U);
  EXPECT_EQ(SignedArea(loops[0]), 1);
  EXPECT_EQ(SignedArea(loops[1]), 1);
}

TEST(Contours, RandomMasksKeepAreaAndOnlyRightAngleCorners) {
  std::mt19937_64 rng(11);
  for (int iteration = 0; iteration < 500; ++iteration) {
    const int w = 1 + static_cast<int>(rng() % 30);
    const int h = 1 + static_cast<int>(rng() % 30);
    std::vector<uint8_t> mask(static_cast<std::size_t>(w * h));
    int64_t dark = 0;
    for (auto& m : mask) {
      m = static_cast<uint8_t>(rng() % 2);
      dark += m;
    }
    int64_t area = 0;
    for (const auto& loop : TraceLoops(mask, w, h)) {
      area += SignedArea(loop);
      for (std::size_t i = 0; i < loop.size(); ++i) {
        const GridPoint& a = loop[(i + loop.size() - 1) % loop.size()];
        const GridPoint& b = loop[i];
        const GridPoint& c = loop[(i + 1) % loop.size()];
        const bool ab_horizontal = a.y == b.y;
        const bool bc_horizontal = b.y == c.y;
        ASSERT_TRUE(ab_horizontal != bc_horizontal) << "not a corner";
        ASSERT_TRUE(a.x == b.x || a.y == b.y);
      }
    }
    ASSERT_EQ(area, dark) << "iteration " << iteration;
  }
}

TEST(Contours, RoundedLoopStartsAndEndsAtTheSamePoint) {
  Path path;
  AddRoundedLoop(path, TraceLoops(Mask({"##", "#."}), 2, 2)[0], 0, 0, 512, 256,
                 3);
  ASSERT_FALSE(path.empty());
  EXPECT_EQ(path.verbs().front(), static_cast<uint8_t>(Verb::kMove));
  EXPECT_EQ(path.verbs().back(), static_cast<uint8_t>(Verb::kClose));
  EXPECT_EQ(path.groups(), std::vector<uint16_t>{3});
  const auto& p = path.points();
  EXPECT_EQ(p[p.size() - 2], p[0]);
  EXPECT_EQ(p[p.size() - 1], p[1]);
}

}
}
