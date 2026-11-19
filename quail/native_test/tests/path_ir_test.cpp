/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/path_ir.h"

#include <gtest/gtest.h>

#include <cstddef>
#include <cstdint>
#include <random>

#include "encoder/encoder.h"
#include "geometry/builder.h"
#include "style_catalog.h"
#include "test_support.h"

namespace quail::geometry {
namespace {

Geometry Sample(const GeometryOptions& options) {
  const auto code = encoder::EncodeText(test::Bytes("https://example.com/ir"),
                                        encoder::EncodeOptions{});
  Geometry g;
  EXPECT_TRUE(BuildGeometry(code.value(), options, g));
  return g;
}

TEST(PathIr, RoundTripsEveryCatalogStyle) {
  for (const auto& style : test::StyleCatalog()) {
    const Geometry g = Sample(style.options);
    const auto bytes = SerializeIr(g);
    ASSERT_EQ(bytes.size() % 4, 0U);
    Geometry parsed;
    ASSERT_TRUE(ParseIr(bytes, parsed)) << style.name;
    ASSERT_EQ(parsed.layers.size(), g.layers.size());
    for (std::size_t i = 0; i < g.layers.size(); ++i) {
      EXPECT_EQ(parsed.layers[i].role, g.layers[i].role);
      EXPECT_EQ(parsed.layers[i].path.verbs(), g.layers[i].path.verbs());
      EXPECT_EQ(parsed.layers[i].path.points(), g.layers[i].path.points());
      EXPECT_EQ(parsed.layers[i].path.groups(), g.layers[i].path.groups());
    }
    EXPECT_EQ(SerializeIr(parsed), bytes);
  }
}

TEST(PathIr, HeaderFollowsAdr0006) {
  const auto bytes = SerializeIr(Sample(GeometryOptions{}));
  EXPECT_EQ(std::string(bytes.begin(), bytes.begin() + 4), "QPIR");
  EXPECT_EQ(bytes[4] | (bytes[5] << 8), 1);
  EXPECT_EQ(bytes[8] | (bytes[9] << 8), 1024);
  EXPECT_EQ(static_cast<std::size_t>(bytes[24] | (bytes[25] << 8) |
                                     (bytes[26] << 16)),
            bytes.size());
}

TEST(PathIr, RejectsTruncatedAndCorruptedBuffers) {
  const auto bytes = SerializeIr(Sample(GeometryOptions{}));
  Geometry g;
  for (std::size_t n = 0; n < bytes.size(); n += 7) {
    EXPECT_FALSE(ParseIr(std::span<const uint8_t>(bytes.data(), n), g));
  }
  std::mt19937_64 rng(3);
  for (int i = 0; i < 2000; ++i) {
    auto copy = bytes;
    copy[rng() % copy.size()] ^= static_cast<uint8_t>(1U << (rng() % 8));
    (void)ParseIr(copy, g);
  }
}

}
}
