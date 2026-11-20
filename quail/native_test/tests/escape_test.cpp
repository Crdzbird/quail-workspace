/* SPDX-License-Identifier: Apache-2.0 */
#include <gtest/gtest.h>

#include <cstdint>
#include <string>
#include <string_view>

#include "Utf.h"

namespace ZXing {
std::wstring QuailUnusedEscapeNonGraphical(std::wstring_view str);
std::string QuailUnusedEscapeNonGraphical(std::string_view utf8);
}

namespace {

TEST(Escape, MatchesZxingForEveryCodePoint) {
  for (uint32_t u = 0; u <= 0x10FFFF; ++u) {
    const std::wstring one(1, static_cast<wchar_t>(u));
    ASSERT_EQ(ZXing::EscapeNonGraphical(one),
              ZXing::QuailUnusedEscapeNonGraphical(one))
        << u;
  }
}

TEST(Escape, MatchesZxingForMixedText) {
  for (const std::string text :
       {"plain", "tab\there\r\n", "\x7f", "caf\xC3\xA9 \xE6\xBC\xA2",
        "\xC2\xA0nbsp\xE2\x80\x87\xEF\xBF\xBD", "\xF0\x9F\x98\x80 emoji",
        "\xC2\x85\xE2\x80\xA8\xEF\xBF\xBE", ""}) {
    EXPECT_EQ(ZXing::EscapeNonGraphical(std::string_view(text)),
              ZXing::QuailUnusedEscapeNonGraphical(std::string_view(text)));
  }
  EXPECT_EQ(ZXing::EscapeNonGraphical(std::string_view("a\tb")), "a<HT>b");
}

}
