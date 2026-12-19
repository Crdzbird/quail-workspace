/* SPDX-License-Identifier: Apache-2.0 */
#include <gtest/gtest.h>

#include "encoder/encoder.h"
#include "encoder/segments.h"
#include "encoder/tables.h"
#include "test_support.h"

namespace quail::encoder {
namespace {

std::string BitString(const BitBuffer& bits) {
  std::string out;
  for (std::size_t i = 0; i < bits.size(); ++i) {
    out.push_back(bits[i] ? '1' : '0');
  }
  return out;
}

TEST(Conformance, NumericExampleOfSection7_4_3) {
  EXPECT_EQ(BitString(MakeNumeric("01234567").bits),
            "000000110001010110011000011");
}

TEST(Conformance, AlphanumericExampleOfSection7_4_4) {
  EXPECT_EQ(BitString(MakeAlphanumeric("AC-42").bits),
            "0011100111011100111001000010");
}

TEST(Conformance, AnnexIVersion1MDataAndErrorCorrectionCodewords) {
  const std::vector<Segment> segments = {MakeNumeric("01234567")};
  const std::vector<uint8_t> data =
      DataCodewords(segments, 1, EccLevel::kMedium);
  const std::vector<uint8_t> expected_data = {
      0x10, 0x20, 0x0C, 0x56, 0x61, 0x80, 0xEC, 0x11,
      0xEC, 0x11, 0xEC, 0x11, 0xEC, 0x11, 0xEC, 0x11};
  EXPECT_EQ(data, expected_data);
  const std::vector<uint8_t> all =
      InterleavedCodewords(data, 1, EccLevel::kMedium);
  const std::vector<uint8_t> expected_ecc = {0xA5, 0x24, 0xD4, 0xC1, 0xED,
                                             0x36, 0xC7, 0x87, 0x2C, 0x55};
  EXPECT_EQ(std::vector<uint8_t>(all.begin() + 16, all.end()), expected_ecc);
}

struct Capacity {
  EccLevel ecc;
  int version;
  int numeric;
  int alphanumeric;
  int byte;
};

class CapacityTable : public ::testing::TestWithParam<Capacity> {};

TEST_P(CapacityTable, MaximumFitsAndOneMoreFails) {
  const Capacity c = GetParam();
  const EncodeOptions options{c.ecc,     c.version, c.version,
                              kAutoMask, false,     EciPolicy::kNever};
  const auto check = [&](const std::string& fits, const std::string& over) {
    EXPECT_TRUE(EncodeText(test::Bytes(fits), options).ok());
    const auto failure = EncodeText(test::Bytes(over), options);
    ASSERT_FALSE(failure.ok());
    EXPECT_EQ(failure.error().code, ErrorCode::kCapacityExceeded);
  };
  check(std::string(static_cast<std::size_t>(c.numeric), '7'),
        std::string(static_cast<std::size_t>(c.numeric + 1), '7'));
  check(std::string(static_cast<std::size_t>(c.alphanumeric), 'Q'),
        std::string(static_cast<std::size_t>(c.alphanumeric + 1), 'Q'));
  check(std::string(static_cast<std::size_t>(c.byte), 'q'),
        std::string(static_cast<std::size_t>(c.byte + 1), 'q'));
}

INSTANTIATE_TEST_SUITE_P(
    Table7, CapacityTable,
    ::testing::Values(Capacity{EccLevel::kLow, 1, 41, 25, 17},
                      Capacity{EccLevel::kMedium, 1, 34, 20, 14},
                      Capacity{EccLevel::kQuartile, 1, 27, 16, 11},
                      Capacity{EccLevel::kHigh, 1, 17, 10, 7},
                      Capacity{EccLevel::kLow, 10, 652, 395, 271},
                      Capacity{EccLevel::kHigh, 10, 288, 174, 119},
                      Capacity{EccLevel::kLow, 40, 7089, 4296, 2953},
                      Capacity{EccLevel::kMedium, 40, 5596, 3391, 2331},
                      Capacity{EccLevel::kQuartile, 40, 3993, 2420, 1663},
                      Capacity{EccLevel::kHigh, 40, 3057, 1852, 1273}));

}
}
