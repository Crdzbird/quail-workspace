/* SPDX-License-Identifier: Apache-2.0 */
#include <gtest/gtest.h>

#include "encoder/encoder.h"
#include "encoder/tables.h"
#include "test_support.h"

namespace quail::encoder {
namespace {

constexpr std::array<const char*, 4> kLevelNames = {"L", "M", "Q", "H"};

TEST(RoundTrip, ZxingReadsEveryKindVersionAndLevel) {
  std::mt19937_64 rng(test::Seed(0x726F756EULL));
  const int iterations = test::Iterations(3000);
  for (int i = 0; i < iterations; ++i) {
    const auto kind = static_cast<test::PayloadKind>(rng() % 6);
    const auto ecc = static_cast<EccLevel>(rng() % 4);
    const int version = 1 + static_cast<int>(rng() % 40);
    const int capacity = NumDataCodewords(ecc, version);
    const int length =
        static_cast<int>(rng() % static_cast<unsigned>(capacity));
    const auto payload = test::RandomPayload(rng, kind, length);
    const EncodeOptions options{ecc, 1, 40, kAutoMask, false, EciPolicy::kAuto};
    const auto code = kind == test::PayloadKind::kBinary
                          ? EncodeBinary(payload, options)
                          : EncodeText(payload, options);
    if (!code.ok()) {
      EXPECT_TRUE(
          code.error().code == ErrorCode::kCapacityExceeded ||
          (payload.empty() && code.error().code == ErrorCode::kEmptyPayload));
      continue;
    }
    const test::Decoded decoded = test::DecodeWithZxing(code.value());
    ASSERT_TRUE(decoded.ok)
        << "iteration " << i << " kind " << static_cast<int>(kind) << " length "
        << payload.size() << " version " << code.value().version;
    EXPECT_EQ(decoded.bytes, payload) << "iteration " << i;
    EXPECT_EQ(decoded.ec_level,
              kLevelNames.at(static_cast<std::size_t>(code.value().ecc)));
    EXPECT_EQ(decoded.version, std::to_string(code.value().version));
  }
}

TEST(RoundTrip, ZxingReadsMaximumCapacityAtEveryVersionAndLevel) {
  std::mt19937_64 rng(0x6D6178ULL);
  for (int version = kMinVersion; version <= kMaxVersion; ++version) {
    for (int level = 0; level < 4; ++level) {
      const auto ecc = static_cast<EccLevel>(level);
      const int count_bits = CharCountBits(Mode::kByte, version);
      const int max_bytes =
          ((NumDataCodewords(ecc, version) * 8) - 4 - count_bits) / 8;
      const auto payload =
          test::RandomPayload(rng, test::PayloadKind::kBinary, max_bytes);
      const EncodeOptions options{ecc,       version, version,
                                  kAutoMask, false,   EciPolicy::kNever};
      const auto code = EncodeBinary(payload, options);
      ASSERT_TRUE(code.ok()) << version << " " << level;
      const test::Decoded decoded = test::DecodeWithZxing(code.value());
      ASSERT_TRUE(decoded.ok) << version << " " << level;
      EXPECT_EQ(decoded.bytes, payload);
      auto over = payload;
      over.push_back(0x42);
      EXPECT_FALSE(EncodeBinary(over, options).ok());
    }
  }
}

TEST(RoundTrip, EveryMaskDecodes) {
  const auto payload =
      test::Bytes("quail https://example.com/Q?a=1 0123456789");
  for (int mask = 0; mask < 8; ++mask) {
    for (int version : {1, 7, 21, 40}) {
      const EncodeOptions options{EccLevel::kQuartile, version, 40, mask, false,
                                  EciPolicy::kAuto};
      const auto code = EncodeText(payload, options);
      ASSERT_TRUE(code.ok());
      EXPECT_EQ(code.value().mask, mask);
      const test::Decoded decoded = test::DecodeWithZxing(code.value());
      ASSERT_TRUE(decoded.ok) << "mask " << mask << " version " << version;
      EXPECT_EQ(decoded.bytes, payload);
    }
  }
}

}
}
