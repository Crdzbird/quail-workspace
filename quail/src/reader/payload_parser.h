/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_READER_PAYLOAD_PARSER_H_
#define QUAIL_READER_PAYLOAD_PARSER_H_

#include <cstdint>
#include <span>
#include <string>
#include <vector>

namespace quail::reader {

/// The content of a decoded symbol's data codewords.
struct Payload {
  /// Segment content: digits and alphanumerics as ASCII, bytes as stored,
  /// Kanji as Shift JIS.
  std::vector<uint8_t> bytes;
  /// The first ECI assignment, or -1.
  int eci = -1;
  bool kanji = false;
  bool gs1 = false;
  int sequence_index = -1;
  int sequence_size = -1;
  int sequence_parity = -1;
};

/// Parses the segments of `data` (ISO/IEC 18004:2015 section 7.4) for a
/// symbol of `version`. False when the bit stream is malformed.
bool ParsePayload(std::span<const uint8_t> data, int version, Payload& out);

/// The UTF-8 text of `p` and whether it is trustworthy text: UTF-8 when
/// the ECI says so (26) or, without ECI, when the bytes are valid UTF-8;
/// ISO-8859-1 converted to UTF-8 for ECI 3 or invalid UTF-8 without ECI.
/// Other ECIs and Kanji give no text.
bool PayloadText(const Payload& p, std::string& text);

}

#endif
