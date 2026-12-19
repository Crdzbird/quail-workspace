/* SPDX-License-Identifier: Apache-2.0 */
#include "encoder/tables.h"

#include <gtest/gtest.h>

#include "encoder/symbol_matrix.h"
#include "qrcode/QRVersion.h"

namespace quail::encoder {
namespace {

constexpr std::array<ZXing::QRCode::ErrorCorrectionLevel, 4> kZxingLevels = {
    ZXing::QRCode::ErrorCorrectionLevel::Low,
    ZXing::QRCode::ErrorCorrectionLevel::Medium,
    ZXing::QRCode::ErrorCorrectionLevel::Quality,
    ZXing::QRCode::ErrorCorrectionLevel::High,
};

TEST(Tables, MatchZxingVersionTablesForEveryVersionAndLevel) {
  for (int version = kMinVersion; version <= kMaxVersion; ++version) {
    const auto* zx = ZXing::QRCode::Version::Model2(version);
    ASSERT_NE(zx, nullptr);
    EXPECT_EQ(AlignmentPositions(version), zx->alignmentPatternCenters())
        << "version " << version;
    EXPECT_EQ(NumRawDataModules(version) / 8, zx->totalCodewords());
    for (int level = 0; level < 4; ++level) {
      const auto ecc = static_cast<EccLevel>(level);
      const auto& blocks = zx->ecBlocksForLevel(
          kZxingLevels.at(static_cast<std::size_t>(level)));
      EXPECT_EQ(EccCodewordsPerBlock(ecc, version), blocks.ecCodewordsPerBlock);
      EXPECT_EQ(NumBlocks(ecc, version), blocks.numBlocks());
    }
  }
}

TEST(Tables, RawDataModulesEqualNonFunctionModules) {
  for (int version = kMinVersion; version <= kMaxVersion; ++version) {
    const Matrix matrix(version);
    int free = 0;
    for (int y = 0; y < matrix.size(); ++y) {
      for (int x = 0; x < matrix.size(); ++x) {
        free += matrix.function(x, y) ? 0 : 1;
      }
    }
    EXPECT_EQ(NumRawDataModules(version), free) << "version " << version;
  }
}

TEST(Tables, CharacterCountBitsFollowTable3) {
  EXPECT_EQ(CharCountBits(Mode::kNumeric, 9), 10);
  EXPECT_EQ(CharCountBits(Mode::kNumeric, 10), 12);
  EXPECT_EQ(CharCountBits(Mode::kNumeric, 27), 14);
  EXPECT_EQ(CharCountBits(Mode::kAlphanumeric, 26), 11);
  EXPECT_EQ(CharCountBits(Mode::kByte, 9), 8);
  EXPECT_EQ(CharCountBits(Mode::kByte, 40), 16);
  EXPECT_EQ(CharCountBits(Mode::kKanji, 40), 12);
  EXPECT_EQ(CharCountBits(Mode::kEci, 1), 0);
}

}
}
