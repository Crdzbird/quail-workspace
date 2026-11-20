/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_READER_SECOND_CHANCE_H_
#define QUAIL_READER_SECOND_CHANCE_H_

#include <cstdint>
#include <span>
#include <vector>

#include "ImageView.h"
#include "reader/symbol.h"

namespace quail::reader {

/// The second chance of R19 and ADR 0018: finds finder patterns of any
/// eye shape, estimates the grid (with the bottom-right alignment pattern
/// when found), samples module centres and decodes them with the in-house
/// matrix decoder. Only Reed-Solomon-validated symbols are returned, at
/// most `max_symbols`. `hidden` (empty or one byte per module of the
/// expected symbol) marks modules to correct as erasures.
std::vector<Symbol> SecondChance(const ZXing::ImageView& view,
                                 std::span<const uint8_t> hidden,
                                 int max_symbols);

}

#endif
