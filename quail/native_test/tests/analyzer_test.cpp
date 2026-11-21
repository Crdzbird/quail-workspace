/* SPDX-License-Identifier: Apache-2.0 */
#include "analyzer/analyzer.h"

#include <gtest/gtest.h>

#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <vector>

#include "analyzer/envelope.h"
#include "analyzer_suite.h"
#include "c_api/quail.h"
#include "encoder/encoder.h"
#include "geometry/builder.h"
#include "geometry/path_ir.h"
#include "outlines.h"
#include "test_support.h"

namespace {

using quail::analyzer::Check;
using quail::analyzer::Threshold;
using quail::analyzer::Verdict;
using quail::geometry::EyeShape;
using quail::geometry::GeometryOptions;
using quail::geometry::kUnit;
using quail::geometry::ModuleShape;

quail::encoder::QrCode Code(int version, quail::encoder::EccLevel ecc) {
  quail::encoder::EncodeOptions o;
  o.ecc = ecc;
  o.min_version = version;
  o.boost_ecc = false;
  return quail::encoder::EncodeText(quail::test::Bytes("quail analyzer"), o)
      .value();
}

quail::analyzer::Analysis Analyze(const quail::encoder::QrCode& code,
                                  const GeometryOptions& options) {
  quail::geometry::Geometry g;
  EXPECT_TRUE(quail::geometry::BuildGeometry(code, options, g));
  quail::analyzer::Measurements m;
  EXPECT_TRUE(quail::analyzer::Measure(code, options.hidden, g, m));
  return quail::analyzer::Judge(m, quail::analyzer::DefaultThresholds());
}

int32_t Value(const quail::analyzer::Analysis& a, Check c) {
  return a.checks.at(static_cast<std::size_t>(c)).value;
}

TEST(Analyzer, MarginRunsFromFailThroughWarnToIdeal) {
  const Threshold lower{.ideal = 0, .warn = 500, .fail = 1000};
  EXPECT_EQ(quail::analyzer::Margin(0, lower), 1000);
  EXPECT_EQ(quail::analyzer::Margin(250, lower), 750);
  EXPECT_EQ(quail::analyzer::Margin(500, lower), 500);
  EXPECT_EQ(quail::analyzer::Margin(750, lower), 250);
  EXPECT_EQ(quail::analyzer::Margin(1000, lower), 0);
  EXPECT_EQ(quail::analyzer::Margin(999, lower), 1);
  const Threshold higher{.ideal = 4000, .warn = 1000, .fail = 0};
  EXPECT_EQ(quail::analyzer::Margin(4000, higher), 1000);
  EXPECT_EQ(quail::analyzer::Margin(1000, higher), 500);
  EXPECT_EQ(quail::analyzer::Margin(500, higher), 250);
  EXPECT_EQ(quail::analyzer::Margin(0, higher), 0);
}

TEST(Analyzer, PlainSymbolsAreIdeal) {
  for (const int version : {1, 7, 25, 40}) {
    const auto a =
        Analyze(Code(version, quail::encoder::EccLevel::kMedium), {});
    EXPECT_EQ(a.verdict, Verdict::kOk) << version;
    EXPECT_EQ(a.score, 100) << version;
    EXPECT_EQ(Value(a, Check::kCodewords), 0);
    EXPECT_EQ(Value(a, Check::kFormat), 0);
    EXPECT_EQ(Value(a, Check::kQuietZone), 4000);
    EXPECT_EQ(Value(a, Check::kInk), 1000);
    EXPECT_EQ(a.measurements.wrong_modules, 0);
    EXPECT_EQ(a.measurements.flags, 0U);
  }
}

TEST(Analyzer, MissingQuietZoneIsRiskyButNotFailing) {
  GeometryOptions o;
  o.quiet_zone = 0;
  const auto a = Analyze(Code(3, quail::encoder::EccLevel::kMedium), o);
  EXPECT_EQ(Value(a, Check::kQuietZone), 0);
  EXPECT_EQ(a.verdict, Verdict::kRisky);
  EXPECT_GT(a.checks.at(static_cast<std::size_t>(Check::kQuietZone)).margin, 0);
  EXPECT_NE(a.measurements.flags & quail::analyzer::kFlagQuietZoneBelowIso, 0U);
}

TEST(Analyzer, HiddenModulesPastCapacityFail) {
  const auto code = Code(5, quail::encoder::EccLevel::kLow);
  GeometryOptions o;
  o.hidden.assign(code.modules.size(), 1);
  const auto a = Analyze(code, o);
  EXPECT_GT(Value(a, Check::kCodewords), 1000);
  EXPECT_EQ(a.verdict, Verdict::kFailing);
  EXPECT_GT(a.measurements.hidden_modules, 0);
}

TEST(Analyzer, GappedFindersAndThinDotsAreFlagged) {
  GeometryOptions o;
  o.data = {.shape = ModuleShape::kCircle, .scale = kUnit / 3, .radius = 0};
  o.finder_frame.shape = EyeShape::kAsData;
  o.finder_ball.shape = EyeShape::kAsData;
  const auto a = Analyze(Code(4, quail::encoder::EccLevel::kHigh), o);
  EXPECT_EQ(Value(a, Check::kFinders), 1000);
  EXPECT_LT(Value(a, Check::kInk), 200);
  EXPECT_NE(a.verdict, Verdict::kOk);
}

TEST(Analyzer, ReadsACodePlacedOffCentreInAFigure) {
  GeometryOptions o;
  o.silhouette = {.kind = quail::geometry::SilhouetteKind::kPolygon,
                  .param = 0,
                  .points = quail::test::OutlinePoints("rabbit"),
                  .fit = quail::geometry::SilhouetteFit::kSeamless,
                  .placement = quail::geometry::SilhouettePlacement::kWidest};
  const auto a = Analyze(Code(5, quail::encoder::EccLevel::kMedium), o);
  EXPECT_EQ(Value(a, Check::kCodewords), 0);
  EXPECT_LT(Value(a, Check::kFinders), 1000);
  EXPECT_GE(Value(a, Check::kQuietZone), 1000);
  EXPECT_EQ(a.verdict, Verdict::kOk);
}

TEST(Analyzer, RejectsGeometryOfAnotherSize) {
  const auto small = Code(1, quail::encoder::EccLevel::kMedium);
  const auto large = Code(10, quail::encoder::EccLevel::kMedium);
  quail::geometry::Geometry g;
  ASSERT_TRUE(quail::geometry::BuildGeometry(large, {}, g));
  g.width += kUnit;
  quail::analyzer::Measurements m;
  EXPECT_FALSE(quail::analyzer::Measure(small, {}, g, m));
  std::vector<uint8_t> hidden(3, 0);
  EXPECT_FALSE(quail::analyzer::Measure(large, hidden, g, m));
}

TEST(Envelope, ChecksEachBound) {
  using quail::analyzer::CheckEnvelope;
  const quail::analyzer::EnvelopeInput none;
  EXPECT_EQ(CheckEnvelope({}, none), 0U);
  GeometryOptions o;
  o.data = {.shape = ModuleShape::kCircle, .scale = kUnit / 2, .radius = 0};
  EXPECT_EQ(CheckEnvelope(o, none), quail::analyzer::kViolationDataShape);
  o = {};
  o.finder_ball.shape = EyeShape::kDiamond;
  EXPECT_EQ(CheckEnvelope(o, none), quail::analyzer::kViolationFinderShape);
  o = {};
  o.finder_frame = {.shape = EyeShape::kRounded,
                    .radii = {2 * kUnit, 0, 0, 0},
                    .mirror = true};
  EXPECT_EQ(CheckEnvelope(o, none), quail::analyzer::kViolationFinderShape);
  o = {};
  o.finder_frame.shape = EyeShape::kCircle;
  EXPECT_EQ(CheckEnvelope(o, none), quail::analyzer::kViolationFinderShape);
  o = {};
  o.alignment_ball.shape = EyeShape::kAsData;
  EXPECT_EQ(CheckEnvelope(o, none), quail::analyzer::kViolationAlignmentShape);
  o = {};
  o.quiet_zone = 1;
  EXPECT_EQ(CheckEnvelope(o, none), quail::analyzer::kViolationQuietZone);
  const quail::analyzer::EnvelopeInput low{
      .logo = quail::analyzer::LogoFit::kBeyondBudget,
      .contrast_milli = 2900,
      .module_pixels_milli = 2500,
      .inverted = true,
      .unmeasured = true,
  };
  EXPECT_EQ(CheckEnvelope({}, low),
            quail::analyzer::kViolationLogo |
                quail::analyzer::kViolationContrast |
                quail::analyzer::kViolationModulePixels |
                quail::analyzer::kViolationInverted |
                quail::analyzer::kViolationUnmeasured);
}

TEST(Envelope, EveryStyleInsideDecodes) {
  const int count = quail::test::Iterations(120);
  int read = 0;
  for (int i = 0; i < count; ++i) {
    const auto c = quail::test::MakeEnvelopeCase(7, i);
    quail::geometry::Geometry g;
    ASSERT_TRUE(quail::geometry::BuildGeometry(c.code, c.options, g)) << c.id;
    for (const int ppm : {3, 4}) {
      const auto image = quail::test::RenderCase(c, g, ppm, false);
      EXPECT_TRUE(quail::test::ZxingReads(image, c.payload))
          << c.id << " at " << ppm;
      EXPECT_TRUE(quail::test::QuailReads(image, c.payload, false))
          << c.id << " at " << ppm;
      read += 1;
    }
  }
  std::printf("envelope styles decoded by zxing-cpp and quail: %d images\n",
              read);
}

TEST(AnalyzerCApi, AnalyzesAndChecksTheEnvelope) {
  const auto code = Code(2, quail::encoder::EccLevel::kQuartile);
  quail::geometry::Geometry g;
  ASSERT_TRUE(quail::geometry::BuildGeometry(code, {}, g));
  const auto ir = quail::geometry::SerializeIr(g);
  qr_analysis out{};
  out.struct_size = sizeof(qr_analysis);
  ASSERT_EQ(qr_analyze(2, 2, code.modules.data(), nullptr, ir.data(),
                       static_cast<int64_t>(ir.size()), &out),
            QR_OK);
  EXPECT_EQ(out.score, 100);
  EXPECT_EQ(out.verdict, 0);
  EXPECT_EQ(out.checks[5].value, 4000);
  EXPECT_EQ(qr_analyze(41, 2, code.modules.data(), nullptr, ir.data(),
                       static_cast<int64_t>(ir.size()), &out),
            QR_ERR_INVALID_ARGUMENT);
  out.struct_size = 4;
  EXPECT_EQ(qr_analyze(2, 2, code.modules.data(), nullptr, ir.data(),
                       static_cast<int64_t>(ir.size()), &out),
            QR_ERR_INVALID_ARGUMENT);

  qr_geometry_options options{};
  options.struct_size = sizeof(qr_geometry_options);
  options.quiet_zone = 1;
  options.timing_as_data = 1;
  options.data = {.shape = 0, .scale = kUnit, .radius = 0};
  options.timing = options.data;
  qr_envelope_input input{};
  input.struct_size = sizeof(qr_envelope_input);
  input.contrast_milli = 21000;
  uint32_t violations = 0;
  ASSERT_EQ(qr_envelope_check(&options, &input, &violations), QR_OK);
  EXPECT_EQ(violations,
            static_cast<uint32_t>(quail::analyzer::kViolationQuietZone));
  input.logo = 3;
  EXPECT_EQ(qr_envelope_check(&options, &input, &violations),
            QR_ERR_INVALID_ARGUMENT);
}

}
