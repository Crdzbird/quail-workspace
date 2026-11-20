/* SPDX-License-Identifier: Apache-2.0 */
#include <gtest/gtest.h>

#include <cstdint>
#include <vector>

#include "c_api/quail.h"
#include "corpus.h"
#include "degrade.h"
#include "read_support.h"

namespace quail::test {
namespace {

qr_quality Measure(const Gray& g) {
  qr_quality q{};
  q.struct_size = sizeof q;
  const auto frame = FrameOf(g.pixels, g.width, g.height, g.width);
  EXPECT_EQ(qr_measure(&frame, &q), QR_OK);
  return q;
}

TEST(Quality, TracksBlurContrastLightAndGlare) {
  const CorpusEntry clean{.id = "q", .style = 0, .degrade = Degrade::kClean};
  const Gray sharp = RenderEntry(clean);
  Gray blurred = sharp;
  BoxBlur(blurred, 2);
  Gray dim = sharp;
  Remap(dim, 20, 90);
  Gray glare = sharp;
  Glare(glare, glare.width / 2, glare.height / 2, glare.width / 4);
  const auto s = Measure(sharp);
  EXPECT_GT(s.sharpness, 4 * Measure(blurred).sharpness);
  EXPECT_GT(s.contrast, 180);
  EXPECT_LT(Measure(dim).contrast, 80);
  EXPECT_GT(Measure(dim).sharpness, Measure(blurred).sharpness);
  EXPECT_LT(Measure(dim).brightness, 90);
  EXPECT_GT(Measure(glare).glare, s.glare);
}

TEST(Quality, ValidatesItsArguments) {
  const std::vector<uint8_t> pixels(16, 0);
  auto frame = FrameOf(pixels, 4, 4, 4);
  qr_quality q{};
  EXPECT_EQ(qr_measure(&frame, &q), QR_ERR_INVALID_ARGUMENT);
  q.struct_size = sizeof q;
  EXPECT_EQ(qr_measure(nullptr, &q), QR_ERR_INVALID_ARGUMENT);
  frame.width = 9;
  EXPECT_EQ(qr_measure(&frame, &q), QR_ERR_INVALID_ARGUMENT);
  frame.width = 4;
  frame.format = 1;
  EXPECT_EQ(qr_measure(&frame, &q), QR_ERR_INVALID_ARGUMENT);
}

}
}
