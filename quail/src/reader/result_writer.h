/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_READER_RESULT_WRITER_H_
#define QUAIL_READER_RESULT_WRITER_H_

#include <cstdint>
#include <vector>

#include "Barcode.h"
#include "reader/frame.h"
#include "reader/symbol.h"

namespace quail::reader {

/// Magic number that starts a read result ("QRR1", little-endian).
inline constexpr uint32_t kResultMagic = 0x31525251U;

/// The zxing-cpp result `b` as a [Symbol].
Symbol FromBarcode(const ZXing::Barcode& b);

/// Serialises `symbols` read from `frame` (format in docs/c-abi.md):
/// corners are mapped back to source pixels.
std::vector<uint8_t> WriteSymbols(const std::vector<Symbol>& symbols,
                                  const Frame& frame);

}

#endif
