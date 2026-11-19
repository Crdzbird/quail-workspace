/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ENCODER_UTF8_H_
#define QUAIL_ENCODER_UTF8_H_

#include <cstdint>
#include <span>
#include <vector>

namespace quail::encoder {

/// One decoded code point and the number of UTF-8 bytes it used.
struct CodePoint {
  uint32_t value = 0;
  int length = 0;
};

/// Decodes strict UTF-8 (RFC 3629): no overlong forms, no surrogates, nothing
/// above U+10FFFF. Returns false on any invalid sequence.
bool DecodeUtf8(std::span<const uint8_t> bytes, std::vector<CodePoint>& out);

}

#endif
