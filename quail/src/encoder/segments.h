/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ENCODER_SEGMENTS_H_
#define QUAIL_ENCODER_SEGMENTS_H_

#include <cstdint>
#include <span>
#include <string_view>
#include <vector>

#include "types.h"

namespace quail::encoder {

/// Appends the low `count` bits of `value` to `bits`, most significant first.
void AppendBits(uint32_t value, int count, std::vector<bool>& bits);

/// True when `c` is an ASCII digit.
bool IsNumeric(uint32_t c);

/// Index of `c` in the alphanumeric table (ISO/IEC 18004:2015 Table 5), or
/// -1 when `c` is not alphanumeric.
int AlphanumericIndex(uint32_t c);

/// A numeric segment. Every byte of `digits` must be an ASCII digit.
Segment MakeNumeric(std::string_view digits);

/// An alphanumeric segment. Every byte must be in the alphanumeric table.
Segment MakeAlphanumeric(std::string_view text);

/// A byte segment holding `data` unchanged.
Segment MakeBytes(std::span<const uint8_t> data);

/// An ECI designator segment for `assignment` (0 to 999999).
Segment MakeEci(int assignment);

/// A Kanji segment from Shift JIS double-byte characters. Returns false when
/// any pair is outside 0x8140-0x9FFC and 0xE040-0xEBBF or the length is odd.
bool MakeKanji(std::span<const uint8_t> sjis, Segment& out);

/// Total bits of `segments` at `version`, or -1 when a character count does
/// not fit its indicator at that version.
int SegmentsBitLength(std::span<const Segment> segments, int version);

}

#endif
