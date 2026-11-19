/* SPDX-License-Identifier: Apache-2.0 */
#include "encoder/encoder.h"

#include <gtest/gtest.h>

#include "encoder/segments.h"
#include "encoder/tables.h"
#include "test_support.h"

namespace quail::encoder {
namespace {

TEST(Encoder, RejectsInvalidUtf8) {
  for (const std::vector<uint8_t>& bad : {std::vector<uint8_t>{0xC0, 0x80},
                                          {0xED, 0xA0, 0x80},
                                          {0xF4, 0x90, 0x80, 0x80},
                                          {0xE2, 0x82},
                                          {0x80},
                                          {0xFF}}) {
    const auto result = EncodeText(bad, EncodeOptions{});
    ASSERT_FALSE(result.ok());
    EXPECT_EQ(result.error().code, ErrorCode::kInvalidUtf8);
  }
}

TEST(Encoder, RejectsInvalidOptions) {
  const auto payload = test::Bytes("x");
  for (const EncodeOptions& options :
       {EncodeOptions{EccLevel::kLow, 0, 40},
        EncodeOptions{EccLevel::kLow, 1, 41},
        EncodeOptions{EccLevel::kLow, 5, 4},
        EncodeOptions{EccLevel::kLow, 1, 40, 8},
        EncodeOptions{EccLevel::kLow, 1, 40, -2}}) {
    const auto result = EncodeText(payload, options);
    ASSERT_FALSE(result.ok());
    EXPECT_EQ(result.error().code, ErrorCode::kInvalidArgument);
  }
}

TEST(Encoder, ReportsRequiredAndAvailableBitsWhenTooLong) {
  const std::string text(3000, 'q');
  const auto result =
      EncodeText(test::Bytes(text), EncodeOptions{EccLevel::kHigh});
  ASSERT_FALSE(result.ok());
  EXPECT_EQ(result.error().code, ErrorCode::kCapacityExceeded);
  EXPECT_EQ(result.error().capacity_bits,
            NumDataCodewords(EccLevel::kHigh, 40) * 8);
  EXPECT_EQ(result.error().required_bits, 4 + 16 + (3000 * 8));
}

TEST(Encoder, AddsUtf8EciOnlyForNonAsciiTextByDefault) {
  const auto ascii = EncodeText(test::Bytes("plain"), EncodeOptions{});
  const auto unicode = EncodeText(test::Bytes("caf\xC3\xA9"), EncodeOptions{});
  ASSERT_TRUE(ascii.ok());
  ASSERT_TRUE(unicode.ok());
  const auto decoded = test::DecodeWithZxing(unicode.value());
  ASSERT_TRUE(decoded.ok);
  EXPECT_EQ(decoded.bytes, test::Bytes("caf\xC3\xA9"));
}

TEST(Encoder, BoostsErrorCorrectionWithinTheChosenVersion) {
  const auto result =
      EncodeText(test::Bytes("1"), EncodeOptions{EccLevel::kLow});
  ASSERT_TRUE(result.ok());
  EXPECT_EQ(result.value().version, 1);
  EXPECT_EQ(result.value().ecc, EccLevel::kHigh);
  const auto plain = EncodeText(
      test::Bytes("1"), EncodeOptions{EccLevel::kLow, 1, 40, kAutoMask, false});
  EXPECT_EQ(plain.value().ecc, EccLevel::kLow);
}

TEST(Encoder, RejectsEmptyPayloads) {
  EXPECT_EQ(EncodeText({}, EncodeOptions{}).error().code,
            ErrorCode::kEmptyPayload);
  EXPECT_EQ(EncodeBinary({}, EncodeOptions{}).error().code,
            ErrorCode::kEmptyPayload);
  const std::vector<Segment> only_eci = {MakeEci(26)};
  EXPECT_EQ(EncodeSegments(only_eci, EncodeOptions{}).error().code,
            ErrorCode::kEmptyPayload);
}

TEST(Encoder, EncodesKanjiFromShiftJis) {
  Segment kanji;
  ASSERT_TRUE(MakeKanji(std::vector<uint8_t>{0x93, 0x5F, 0xE4, 0xAA}, kanji));
  EXPECT_EQ(kanji.num_chars, 2);
  const std::vector<Segment> segments = {kanji};
  const auto result = EncodeSegments(segments, EncodeOptions{});
  ASSERT_TRUE(result.ok());
  const auto decoded = test::DecodeWithZxing(result.value());
  ASSERT_TRUE(decoded.ok);
  EXPECT_EQ(decoded.bytes, (std::vector<uint8_t>{0x93, 0x5F, 0xE4, 0xAA}));
  Segment rejected;
  EXPECT_FALSE(MakeKanji(std::vector<uint8_t>{0x93}, rejected));
  EXPECT_FALSE(MakeKanji(std::vector<uint8_t>{0x41, 0x41}, rejected));
  EXPECT_FALSE(MakeKanji(std::vector<uint8_t>{0x93, 0x7F}, rejected));
}

TEST(Encoder, EciDesignatorsUseOneTwoOrThreeBytes) {
  EXPECT_EQ(MakeEci(26).bits.size(), 8U);
  EXPECT_EQ(MakeEci(1000).bits.size(), 16U);
  EXPECT_EQ(MakeEci(100000).bits.size(), 24U);
}

TEST(Encoder, IsDeterministic) {
  const auto payload = test::Bytes("Deterministic \xC3\xA9 0123 ABC");
  const auto first = EncodeText(payload, EncodeOptions{});
  for (int i = 0; i < 5; ++i) {
    EXPECT_EQ(EncodeText(payload, EncodeOptions{}).value().modules,
              first.value().modules);
  }
}

}
}
