/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_READER_SYMBOL_H_
#define QUAIL_READER_SYMBOL_H_

#include <array>
#include <cstdint>
#include <string>
#include <vector>

#include "reader/frame.h"

namespace quail::reader {

/// Result flag: decoded by the second chance (ADR 0018).
inline constexpr uint32_t kFlagSecondChance = 16;

/// One read symbol, whichever decoder produced it; serialised as in
/// docs/c-abi.md. Corners are in the coordinates of the read view.
struct Symbol {
  int32_t error = 0;
  int32_t version = -1;
  int32_t ecc = -1;
  int32_t mask = -1;
  int32_t uec = -1;
  int32_t orientation = 0;
  uint32_t flags = 0;
  int32_t content_type = 0;
  int32_t sequence_size = -1;
  int32_t sequence_index = -1;
  std::array<Point, 4> corners{};
  std::string format;
  std::string symbology;
  std::string sequence_id;
  std::string text;
  std::vector<uint8_t> bytes;
  std::vector<uint8_t> bytes_eci;
  std::string error_message;
};

}

#endif
