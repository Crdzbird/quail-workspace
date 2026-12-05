/* SPDX-License-Identifier: Apache-2.0 */
#include <gtest/gtest.h>

#include <array>
#include <cstddef>
#include <cstdint>

#include "analyzer/envelope.h"
#include "encoder/encoder.h"
#include "geometry/builder.h"
#include "raster/rasterizer.h"
#include "test_support.h"

namespace quail::geometry {
namespace {

constexpr int32_t kPpm = 8;

encoder::QrCode Code() {
  encoder::EncodeOptions options;
  options.min_version = 4;
  return encoder::EncodeText(test::Bytes("https://example.com/eyes"), options)
      .value();
}

GeometryOptions With(EyeShape frame, EyeShape ball) {
  GeometryOptions o;
  o.finder_frame.shape = frame;
  o.finder_ball.shape = ball;
  o.alignment_frame.shape = frame;
  o.alignment_ball.shape = ball;
  return o;
}

/// Gray at (x, y) in pixels inside module (mx, my) of a code with a quiet
/// zone of 4.
int Gray(const raster::Raster& r, int32_t mx, int32_t my, int32_t x = 4,
         int32_t y = 4) {
  const int32_t px = ((mx + 4) * kPpm) + x;
  const int32_t py = ((my + 4) * kPpm) + y;
  return r.gray.at(
      (static_cast<std::size_t>(py) * static_cast<std::size_t>(r.width)) +
      static_cast<std::size_t>(px));
}

TEST(Eyes, BallOnlyAndFrameOnlyShapesAreRefusedElsewhere) {
  const encoder::QrCode code = Code();
  Geometry g;
  for (const EyeShape ball :
       {EyeShape::kDiamond, EyeShape::kFlower, EyeShape::kPetals}) {
    EXPECT_FALSE(BuildGeometry(code, With(ball, EyeShape::kSquare), g));
    EXPECT_TRUE(BuildGeometry(code, With(EyeShape::kSquare, ball), g));
  }
  EXPECT_FALSE(
      BuildGeometry(code, With(EyeShape::kSquare, EyeShape::kDotted), g));
  EXPECT_TRUE(
      BuildGeometry(code, With(EyeShape::kDotted, EyeShape::kSquare), g));
  GeometryOptions o = With(EyeShape::kSquare, EyeShape::kSquare);
  o.finder_ball.shape = static_cast<EyeShape>(9);
  EXPECT_FALSE(BuildGeometry(code, o, g));
}

TEST(Eyes, NewShapesKeepTheRingsOfAFinderAndDecode) {
  const encoder::QrCode code = Code();
  constexpr std::array<std::array<EyeShape, 2>, 4> kLooks = {{
      {EyeShape::kSquircle, EyeShape::kSquircle},
      {EyeShape::kSquare, EyeShape::kFlower},
      {EyeShape::kSquare, EyeShape::kPetals},
      {EyeShape::kDotted, EyeShape::kCircle},
  }};
  for (const auto& [frame, ball] : kLooks) {
    Geometry g;
    ASSERT_TRUE(BuildGeometry(code, With(frame, ball), g));
    const raster::Raster r = raster::Rasterize(g, kPpm);
    const int32_t far = code.size - 7;
    for (const auto& [x, y] :
         std::array<std::array<int32_t, 2>, 3>{{{0, 0}, {far, 0}, {0, far}}}) {
      EXPECT_LT(Gray(r, x, y + 3), 64) << static_cast<int>(frame);
      EXPECT_LT(Gray(r, x + 3, y), 64) << static_cast<int>(frame);
      EXPECT_GT(Gray(r, x + 1, y + 3), 192) << static_cast<int>(frame);
      EXPECT_GT(Gray(r, x + 5, y + 3), 192) << static_cast<int>(frame);
      EXPECT_LT(Gray(r, x + 3, y + 3), 64) << static_cast<int>(ball);
      EXPECT_LT(Gray(r, x + 2, y + 3), 64) << static_cast<int>(ball);
    }
    EXPECT_TRUE(test::DecodeRaster(raster::Rasterize(g, 6)).ok)
        << static_cast<int>(frame) << " " << static_cast<int>(ball);
  }
}

TEST(Eyes, DottedFramesLeaveGapsBetweenDots) {
  Geometry g;
  ASSERT_TRUE(
      BuildGeometry(Code(), With(EyeShape::kDotted, EyeShape::kSquare), g));
  const raster::Raster r = raster::Rasterize(g, kPpm);
  EXPECT_LT(Gray(r, 0, 3), 64);
  EXPECT_GT(Gray(r, 0, 3, 0, 0), 192);
  EXPECT_GT(Gray(r, 0, 0, 0, 0), 192);
}

TEST(Eyes, LeafRadiiPointEveryFinderAtTheCentre) {
  const encoder::QrCode code = Code();
  GeometryOptions o;
  o.finder_frame = {
      .shape = EyeShape::kRounded, .radii = {2560, 0, 2560, 0}, .mirror = true};
  Geometry g;
  ASSERT_TRUE(BuildGeometry(code, o, g));
  const raster::Raster r = raster::Rasterize(g, kPpm);
  const int32_t far = code.size - 7;
  EXPECT_GT(Gray(r, 0, 0, 1, 1), 192);
  EXPECT_LT(Gray(r, 6, 0, 6, 1), 64);
  EXPECT_GT(Gray(r, far + 6, 0, 6, 1), 192);
  EXPECT_LT(Gray(r, far, 0, 1, 1), 64);
  EXPECT_GT(Gray(r, 0, far + 6, 1, 6), 192);
  EXPECT_LT(Gray(r, 0, far, 1, 1), 64);
}

uint32_t EyeViolations(const GeometryOptions& o) {
  return analyzer::CheckEnvelope(o, {}) &
         (analyzer::kViolationFinderShape | analyzer::kViolationAlignmentShape);
}

EyeStyle Leaf(int32_t r) {
  return {.shape = EyeShape::kRounded, .radii = {r, 0, r, 0}, .mirror = true};
}

TEST(Eyes, TheEnvelopeTakesSquirclesAndKeepsTheOtherNewShapesOutside) {
  for (const auto& [frame, ball] : std::array<std::array<EyeShape, 2>, 4>{{
           {EyeShape::kSquircle, EyeShape::kSquircle},
           {EyeShape::kSquircle, EyeShape::kCircle},
           {EyeShape::kSquare, EyeShape::kSquircle},
           {EyeShape::kSquircle, EyeShape::kSquare},
       }}) {
    EXPECT_EQ(EyeViolations(With(frame, ball)), 0U)
        << static_cast<int>(frame) << " " << static_cast<int>(ball);
  }
  for (const auto& [frame, ball] : std::array<std::array<EyeShape, 2>, 4>{{
           {EyeShape::kSquare, EyeShape::kFlower},
           {EyeShape::kSquare, EyeShape::kPetals},
           {EyeShape::kDotted, EyeShape::kCircle},
           {EyeShape::kSquircle, EyeShape::kFlower},
       }}) {
    EXPECT_NE(EyeViolations(With(frame, ball)), 0U)
        << static_cast<int>(frame) << " " << static_cast<int>(ball);
  }
  GeometryOptions o;
  o.finder_ball = Leaf(kUnit);
  o.finder_frame = Leaf((kUnit * 3) / 2);
  EXPECT_EQ(EyeViolations(o), 0U);
  o.finder_frame = Leaf(2 * kUnit);
  EXPECT_NE(EyeViolations(o), 0U);
}

}
}
