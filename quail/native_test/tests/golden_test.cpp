/* SPDX-License-Identifier: Apache-2.0 */
#include <gtest/gtest.h>

#include <array>
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <sstream>
#include <string>

#include "encoder/encoder.h"

namespace quail::encoder {
namespace {

uint64_t Fnv1a64(const std::vector<uint8_t>& bytes) {
  uint64_t hash = 0xcbf29ce484222325ULL;
  for (const uint8_t b : bytes) {
    hash = (hash ^ b) * 0x100000001b3ULL;
  }
  return hash;
}

std::vector<uint8_t> FromHex(const std::string& hex) {
  std::vector<uint8_t> out;
  for (std::size_t i = 0; hex != "-" && i + 1 < hex.size(); i += 2) {
    out.push_back(
        static_cast<uint8_t>(std::stoul(hex.substr(i, 2), nullptr, 16)));
  }
  return out;
}

TEST(Golden, EncoderOutputMatchesCommittedHashes) {
  std::ifstream file(std::string(QUAIL_GOLDEN_DIR) + "/encoder.txt");
  ASSERT_TRUE(file.is_open());
  std::string line;
  int count = 0;
  while (std::getline(file, line)) {
    if (line.empty()) {
      continue;
    }
    std::istringstream in(line);
    int ecc = 0;
    int boost = 0;
    int eci = 0;
    int binary = 0;
    EncodeOptions options;
    std::string hex;
    in >> ecc >> options.min_version >> options.max_version >> options.mask >>
        boost >> eci >> binary >> hex;
    options.ecc = static_cast<EccLevel>(ecc);
    options.boost_ecc = boost == 1;
    options.eci = static_cast<EciPolicy>(eci);
    std::string expected;
    std::getline(in, expected);
    const auto payload = FromHex(hex);
    const auto result = binary == 1 ? EncodeBinary(payload, options)
                                    : EncodeText(payload, options);
    ASSERT_TRUE(result.ok()) << line;
    std::array<char, 80> actual{};
    std::snprintf(
        actual.data(), actual.size(), " %d %d %d %016llx",
        result.value().version, static_cast<int>(result.value().ecc),
        result.value().mask,
        static_cast<unsigned long long>(Fnv1a64(result.value().modules)));
    EXPECT_EQ(std::string(actual.data()), expected) << "line " << count;
    ++count;
  }
  EXPECT_EQ(count, 181);
}

}
}
