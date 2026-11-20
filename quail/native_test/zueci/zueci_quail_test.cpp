/* SPDX-License-Identifier: Apache-2.0 */
#include <gtest/gtest.h>

#include <array>
#include <cstdint>
#include <string>

#include "zueci.h"

namespace {

int ToUtf8(int eci, const std::string& in, std::string& out) {
  std::array<unsigned char, 64> buffer{};
  int length = 0;
  const auto* src = reinterpret_cast<const unsigned char*>(in.data());
  const int status = zueci_eci_to_utf8(eci, src, static_cast<int>(in.size()),
                                       0xFFFD, 0, buffer.data(), &length);
  out.assign(reinterpret_cast<const char*>(buffer.data()),
             static_cast<std::size_t>(length));
  return status;
}

TEST(ZueciQuail, ChineseAndKoreanEcisAreLeftOut) {
  std::string out;
  for (const int eci : {28, 29, 30, 31, 32}) {
    EXPECT_EQ(ToUtf8(eci, "\xB0\xA1", out), ZUECI_ERROR_INVALID_ECI) << eci;
    int length = 0;
    const auto* src = reinterpret_cast<const unsigned char*>("\xB0\xA1");
    EXPECT_EQ(zueci_dest_len_utf8(eci, src, 2, 0xFFFD, 0, &length),
              ZUECI_ERROR_INVALID_ECI);
  }
}

TEST(ZueciQuail, ShiftJisAndTheRestStillConvert) {
  std::string out;
  ASSERT_EQ(ToUtf8(20, "\x93\xFA", out), 0);
  EXPECT_EQ(out, "\xE6\x97\xA5");
  ASSERT_EQ(ToUtf8(3, "\xE9", out), 0);
  EXPECT_EQ(out, "\xC3\xA9");
  ASSERT_EQ(ToUtf8(25, std::string("\x00\x41", 2), out), 0);
  EXPECT_EQ(out, "A");
  ASSERT_EQ(ToUtf8(26, "\xC3\xA9", out), 0);
  EXPECT_EQ(out, "\xC3\xA9");
}

}
