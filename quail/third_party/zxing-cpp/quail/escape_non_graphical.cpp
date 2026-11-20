/* SPDX-License-Identifier: Apache-2.0 */
/* zxing-cpp's EscapeNonGraphical (Utf.cpp, Apache-2.0, Copyright 2016
   Nu-book Inc., 2021 gitlost, 2022 Axel Waggershauser) without streams:
   the original's std::wostringstream links all of libc++'s locale code
   (about 150 KB) into a reader that never asks for escaped text (ADR
   0011). The range checks keep the original's wchar_t arithmetic, so the
   output is identical (native_test/tests/escape_test.cpp checks every
   code point). The vendored Utf.cpp is compiled with its own version
   renamed. */
#include <array>
#include <cstdint>
#include <string>
#include <string_view>

#include "Utf.h"

namespace ZXing {
namespace {

bool IsGraphical(wchar_t wc) {
  if (wc == ' ' || static_cast<unsigned>(wc) - '\t' < 5) {
    return false;
  }
  if (wc < 0xff) {
    return ((wc + 1) & 0x7f) >= 0x21;
  }
  if (wc < 0x2028 || wc - 0x202a < 0xd800 - 0x202a ||
      wc - 0xe000 < 0xfff9 - 0xe000) {
    return true;
  }
  return !(wc - 0xfffc > 0x10ffff - 0xfffc || (wc & 0xfffe) == 0xfffe);
}

bool IsSurrogatePair(std::wstring_view s) {
  return sizeof(wchar_t) == 2 && s.size() >= 2 && s[0] >= 0xd800 &&
         s[0] < 0xdc00 && s[1] >= 0xdc00 && s[1] < 0xe000;
}

void AppendHex(std::wstring& out, uint32_t v, int width) {
  constexpr std::string_view kDigits = "0123456789ABCDEF";
  std::wstring digits;
  for (; v != 0 || static_cast<int>(digits.size()) < width; v >>= 4U) {
    digits.insert(digits.begin(), static_cast<wchar_t>(kDigits[v & 0xfU]));
  }
  out += digits;
}

}

std::wstring EscapeNonGraphical(std::wstring_view str) {
  static constexpr std::array<std::string_view, 33> kNames = {
      "NUL", "SOH", "STX", "ETX", "EOT", "ENQ", "ACK", "BEL", "BS",
      "HT",  "LF",  "VT",  "FF",  "CR",  "SO",  "SI",  "DLE", "DC1",
      "DC2", "DC3", "DC4", "NAK", "SYN", "ETB", "CAN", "EM",  "SUB",
      "ESC", "FS",  "GS",  "RS",  "US",  "DEL",
  };
  std::wstring out;
  for (; !str.empty(); str.remove_prefix(1)) {
    const wchar_t wc = str.front();
    const auto u = static_cast<uint32_t>(wc);
    if (wc < 32 || wc == 127) {
      const auto name = kNames.at(wc == 127 ? 32 : u);
      out += L'<';
      out.append(name.begin(), name.end());
      out += L'>';
      continue;
    }
    if (wc < 128) {
      out += wc;
      continue;
    }
    if (IsSurrogatePair(str)) {
      out.append(str.data(), 2);
      str.remove_prefix(1);
      continue;
    }
    if ((wc < 0xd800 || wc >= 0xe000) && IsGraphical(wc) && wc != 0xA0 &&
        wc != 0x2007 && wc != 0x2000 && wc != 0xfffd) {
      out += wc;
      continue;
    }
    out += L"<U+";
    AppendHex(out, u, u < 256 ? 2 : 4);
    out += L'>';
  }
  return out;
}

std::string EscapeNonGraphical(std::string_view utf8) {
  return ToUtf8(EscapeNonGraphical(FromUtf8(utf8)));
}

}
