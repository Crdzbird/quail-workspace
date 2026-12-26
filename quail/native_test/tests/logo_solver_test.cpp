/* SPDX-License-Identifier: Apache-2.0 */
#include "solver/logo_solver.h"

#include <gtest/gtest.h>

#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <random>
#include <vector>

#include "encoder/encoder.h"
#include "encoder/tables.h"
#include "logo_render.h"
#include "roles/roles.h"
#include "solver/blocks.h"
#include "test_support.h"

namespace quail::solver {
namespace {

using encoder::EccLevel;

constexpr int32_t kUnit = 1024;

LogoRequest Centered(int version, int32_t side, LogoShape shape) {
  const int32_t centre = (encoder::SymbolSize(version) * kUnit) / 2;
  return {.center_x = centre,
          .center_y = centre,
          .width = side,
          .height = side,
          .shape = shape,
          .corner_radius = side / 4,
          .padding = kUnit / 2,
          .budget_numerator = 1,
          .budget_denominator = 2};
}

TEST(Blocks, EveryBlockHoldsItsDataAndErrorCorrectionCodewords) {
  for (int v = 1; v <= 40; ++v) {
    for (int level = 0; level < 4; ++level) {
      const auto ecc = static_cast<EccLevel>(level);
      const auto blocks = CodewordBlocks(v, ecc);
      const int count = encoder::NumBlocks(ecc, v);
      const int raw = encoder::NumRawDataModules(v) / 8;
      ASSERT_EQ(static_cast<int>(blocks.size()), raw);
      std::vector<int> sizes(static_cast<std::size_t>(count), 0);
      for (const int16_t b : blocks) {
        ++sizes.at(static_cast<std::size_t>(b));
      }
      const int short_len = raw / count;
      for (int b = 0; b < count; ++b) {
        const int expected = short_len + (b < count - (raw % count) ? 0 : 1);
        EXPECT_EQ(sizes[static_cast<std::size_t>(b)], expected);
      }
    }
  }
}

TEST(LogoSolver, SmallCentredLogoFitsAndExcavatesOnlyDataModules) {
  const auto solution =
      SolveLogo(10, EccLevel::kHigh, Centered(10, 5 * kUnit, LogoShape::kRect));
  ASSERT_EQ(solution.verdict, LogoVerdict::kFits);
  EXPECT_EQ(solution.allowed, 7);
  EXPECT_LE(solution.worst_affected, solution.allowed);
  const auto info = roles::Classify(10);
  int excavated = 0;
  for (std::size_t i = 0; i < info.size(); ++i) {
    excavated += solution.excavated[i];
    if (solution.excavated[i] != 0) {
      EXPECT_EQ(info[i].role, roles::Role::kData);
    }
  }
  EXPECT_GT(excavated, 0);
  EXPECT_EQ(solution.kept_alignment, 25);
  EXPECT_GE(solution.max_width, 5 * kUnit);
  LogoRequest strict = Centered(10, 5 * kUnit, LogoShape::kRect);
  strict.keep_alignment = false;
  EXPECT_EQ(SolveLogo(10, EccLevel::kHigh, strict).verdict,
            LogoVerdict::kTouchesFunctionPatterns);
}

TEST(LogoSolver, RefusesFunctionPatternsBudgetAndBadInput) {
  LogoRequest finder = Centered(5, 3 * kUnit, LogoShape::kRect);
  finder.center_x = finder.center_y = 4 * kUnit;
  EXPECT_EQ(SolveLogo(5, EccLevel::kHigh, finder).verdict,
            LogoVerdict::kTouchesFunctionPatterns);
  LogoRequest outside = Centered(5, 3 * kUnit, LogoShape::kCircle);
  outside.center_x = kUnit;
  EXPECT_EQ(SolveLogo(5, EccLevel::kHigh, outside).verdict,
            LogoVerdict::kTouchesFunctionPatterns);
  EXPECT_EQ(
      SolveLogo(5, EccLevel::kLow, Centered(5, 12 * kUnit, LogoShape::kRect))
          .verdict,
      LogoVerdict::kExceedsBudget);
  LogoRequest bad = Centered(5, 3 * kUnit, LogoShape::kRect);
  bad.budget_denominator = 0;
  EXPECT_EQ(SolveLogo(5, EccLevel::kLow, bad).verdict, LogoVerdict::kInvalid);
  EXPECT_EQ(SolveLogo(41, EccLevel::kLow, Centered(5, kUnit, LogoShape::kRect))
                .verdict,
            LogoVerdict::kInvalid);
}

int Count(const std::vector<uint8_t>& mask) {
  int n = 0;
  for (const uint8_t m : mask) {
    n += m;
  }
  return n;
}

bool Within(const std::vector<uint8_t>& inner,
            const std::vector<uint8_t>& outer) {
  for (std::size_t i = 0; i < inner.size(); ++i) {
    if (inner[i] != 0 && outer[i] == 0) {
      return false;
    }
  }
  return true;
}

TEST(LogoSolver, OpaqueArtworkExcavatesTheShapeAndNoMore) {
  const std::vector<uint8_t> opaque(16 * 16, 1);
  for (const auto shape :
       {LogoShape::kRect, LogoShape::kRoundedRect, LogoShape::kCircle}) {
    const LogoRequest plain = Centered(6, 9 * kUnit, shape);
    LogoRequest art = plain;
    art.artwork = opaque.data();
    art.artwork_width = art.artwork_height = 16;
    LogoRequest bare = plain;
    bare.padding = 0;
    const auto with_art = SolveLogo(6, EccLevel::kHigh, art);
    const auto shape_only = SolveLogo(6, EccLevel::kHigh, plain);
    const auto unpadded = SolveLogo(6, EccLevel::kHigh, bare);
    ASSERT_EQ(with_art.verdict, LogoVerdict::kFits);
    EXPECT_TRUE(Within(with_art.excavated, shape_only.excavated));
    EXPECT_TRUE(Within(unpadded.excavated, with_art.excavated));
  }
}

TEST(LogoSolver, ArtworkWithGapsExcavatesOnlyAroundWhatShows) {
  const int32_t side = 11 * kUnit;
  std::vector<uint8_t> half(16 * 16, 0);
  for (int y = 0; y < 16; ++y) {
    for (int x = 0; x < 8; ++x) {
      half[static_cast<std::size_t>((y * 16) + x)] = 1;
    }
  }
  LogoRequest art = Centered(10, side, LogoShape::kRect);
  art.artwork = half.data();
  art.artwork_width = art.artwork_height = 16;
  const auto box =
      SolveLogo(10, EccLevel::kHigh, Centered(10, side, LogoShape::kRect));
  const auto left = SolveLogo(10, EccLevel::kHigh, art);
  ASSERT_EQ(left.verdict, LogoVerdict::kFits);
  EXPECT_LT(Count(left.excavated), Count(box.excavated));
  const int size = encoder::SymbolSize(10);
  const int64_t edge = art.center_x + art.padding;
  for (int y = 0; y < size; ++y) {
    for (int x = 0; x < size; ++x) {
      if (left.excavated[static_cast<std::size_t>((y * size) + x)] != 0) {
        EXPECT_LT(int64_t{x} * kUnit, edge) << x << "," << y;
      }
    }
  }
  EXPECT_GT(left.max_width, box.max_width);
}

TEST(LogoSolver, ArtworkSizesAreChecked) {
  const std::vector<uint8_t> one(1, 1);
  LogoRequest missing = Centered(5, 3 * kUnit, LogoShape::kRect);
  missing.artwork_width = missing.artwork_height = 4;
  EXPECT_EQ(SolveLogo(5, EccLevel::kHigh, missing).verdict,
            LogoVerdict::kInvalid);
  LogoRequest empty = Centered(5, 3 * kUnit, LogoShape::kRect);
  empty.artwork = one.data();
  EXPECT_EQ(SolveLogo(5, EccLevel::kHigh, empty).verdict,
            LogoVerdict::kInvalid);
  LogoRequest huge = empty;
  huge.artwork_width = 513;
  huge.artwork_height = 1;
  EXPECT_EQ(SolveLogo(5, EccLevel::kHigh, huge).verdict, LogoVerdict::kInvalid);
  LogoRequest dot = empty;
  dot.artwork_width = dot.artwork_height = 1;
  EXPECT_EQ(SolveLogo(5, EccLevel::kHigh, dot).verdict, LogoVerdict::kFits);
}

TEST(LogoSolver, ReportedMaximumFitsAndSlightlyLargerDoesNot) {
  for (const auto shape :
       {LogoShape::kRect, LogoShape::kRoundedRect, LogoShape::kCircle}) {
    for (int v : {3, 10, 25, 40}) {
      const auto first =
          SolveLogo(v, EccLevel::kQuartile, Centered(v, 2 * kUnit, shape));
      ASSERT_GT(first.max_width, 0);
      const auto at_max = SolveLogo(v, EccLevel::kQuartile,
                                    Centered(v, first.max_width, shape));
      EXPECT_EQ(at_max.verdict, LogoVerdict::kFits);
      const auto above = SolveLogo(v, EccLevel::kQuartile,
                                   Centered(v, first.max_width + kUnit, shape));
      EXPECT_NE(above.verdict, LogoVerdict::kFits) << "version " << v;
    }
  }
}

TEST(LogoSolver, MaximumLogosDecodeUnderBlurAndNoiseAtEveryVersionAndLevel) {
  std::mt19937_64 rng(test::Seed(77));
  int total = 0;
  int read = 0;
  for (int v = 1; v <= 40; ++v) {
    for (int level = 0; level < 4; ++level) {
      const auto ecc = static_cast<EccLevel>(level);
      const auto shape = static_cast<LogoShape>(rng() % 3);
      const auto probe = SolveLogo(v, ecc, Centered(v, 2 * kUnit, shape));
      if (probe.max_width == 0) {
        continue;
      }
      const LogoRequest logo = Centered(v, probe.max_width, shape);
      const auto solution = SolveLogo(v, ecc, logo);
      ASSERT_EQ(solution.verdict, LogoVerdict::kFits);
      const int bytes =
          (((encoder::NumDataCodewords(ecc, v) * 8) - 20) / 8) * 8 / 10;
      const auto payload =
          test::RandomPayload(rng, test::PayloadKind::kBinary, bytes);
      const encoder::EncodeOptions options{
          ecc, v, v, encoder::kAutoMask, false, encoder::EciPolicy::kNever};
      const auto code = encoder::EncodeBinary(payload, options);
      ASSERT_TRUE(code.ok());
      const auto image = test::RenderWithLogo(code.value(), logo,
                                              solution.excavated, 5, {}, rng);
      const auto decoded = test::DecodeRaster(image);
      ++total;
      read += decoded.ok && decoded.bytes == payload ? 1 : 0;
      EXPECT_TRUE(decoded.ok) << "version " << v << " level " << level
                              << " shape " << static_cast<int>(shape);
    }
  }
  std::printf("maximum-size logos decoded under blur and noise: %d of %d\n",
              read, total);
}

}
}
