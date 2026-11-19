/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ENCODER_TABLES_H_
#define QUAIL_ENCODER_TABLES_H_

#include <vector>

#include "types.h"

namespace quail::encoder {

/// Side length in modules of a symbol of the given version.
int SymbolSize(int version);

/// Error correction codewords per block (ISO/IEC 18004:2015 Table 9).
int EccCodewordsPerBlock(EccLevel ecc, int version);

/// Number of error correction blocks (ISO/IEC 18004:2015 Table 9).
int NumBlocks(EccLevel ecc, int version);

/// Modules available for data and error correction codewords, including
/// remainder bits.
int NumRawDataModules(int version);

/// Data codewords available at the given version and level.
int NumDataCodewords(EccLevel ecc, int version);

/// Alignment pattern centre coordinates (ISO/IEC 18004:2015 Table E.1).
std::vector<int> AlignmentPositions(int version);

/// Version group for character count sizes: 0 for 1-9, 1 for 10-26 and
/// 2 for 27-40.
int VersionGroup(int version);

/// Bits of the character count indicator (ISO/IEC 18004:2015 Table 3).
int CharCountBits(Mode mode, int version);

/// Two-bit format code of the level (ISO/IEC 18004:2015 Table 12).
int FormatBits(EccLevel ecc);

}

#endif
