/* SPDX-License-Identifier: Apache-2.0 */
#include <gtest/gtest.h>

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "BitMatrix.h"
#include "ConcentricFinder.h"
#include "Point.h"
#include "encoder/encoder.h"
#include "qrcode/QRDetector.h"

namespace {

constexpr int kScale = 4;
constexpr int kQuiet = 4;

quail::encoder::QrCode Encode() {
  const std::string text = "https://example.com/patches";
  quail::encoder::EncodeOptions options;
  options.min_version = 3;
  options.max_version = 3;
  auto result = quail::encoder::EncodeText(
      std::vector<uint8_t>(text.begin(), text.end()), options);
  EXPECT_TRUE(result.ok());
  return result.value();
}

ZXing::BitMatrix Render(const quail::encoder::QrCode& code) {
  const int side = (code.size + (2 * kQuiet)) * kScale;
  ZXing::BitMatrix image(side, side);
  for (int y = 0; y < code.size; ++y) {
    for (int x = 0; x < code.size; ++x) {
      const int index = (y * code.size) + x;
      if (code.modules[static_cast<std::size_t>(index)] == 0) {
        continue;
      }
      for (int dy = 0; dy < kScale; ++dy) {
        for (int dx = 0; dx < kScale; ++dx) {
          image.set(((x + kQuiet) * kScale) + dx, ((y + kQuiet) * kScale) + dy);
        }
      }
    }
  }
  return image;
}

ZXing::ConcentricPattern FinderAt(int x, int y) {
  const auto centre = [](int m) { return (kQuiet + m + 3.5) * kScale; };
  return {ZXing::PointF{centre(x), centre(y)}, 7.0 * kScale};
}

int Samples(const ZXing::BitMatrix& image,
            const ZXing::QRCode::FinderPatternSet& set) {
  int n = 0;
  for ([[maybe_unused]] auto&& result : ZXing::QRCode::SampleQR(image, set)) {
    ++n;
  }
  return n;
}

TEST(ZxingPatches, CoincidentFinderCentresEndTheSampling) {
  const auto code = Encode();
  const auto image = Render(code);
  const int far = code.size - 7;
  EXPECT_GT(Samples(image, {.bl = FinderAt(0, far),
                            .tl = FinderAt(0, 0),
                            .tr = FinderAt(far, 0)}),
            0);
  EXPECT_EQ(Samples(image, {.bl = FinderAt(0, far),
                            .tl = FinderAt(0, 0),
                            .tr = FinderAt(0, 0)}),
            0);
  EXPECT_EQ(Samples(image, {.bl = FinderAt(0, 0),
                            .tl = FinderAt(0, 0),
                            .tr = FinderAt(far, 0)}),
            0);
}

}
