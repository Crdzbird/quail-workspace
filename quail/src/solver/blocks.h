/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_SOLVER_BLOCKS_H_
#define QUAIL_SOLVER_BLOCKS_H_

#include <cstdint>
#include <vector>

#include "encoder/types.h"

namespace quail::solver {

/// Block index of every codeword in the interleaved stream of a symbol, in
/// the order the encoder writes them (data columns, then error correction
/// columns).
std::vector<int16_t> CodewordBlocks(int version, encoder::EccLevel ecc);

/// Errors each block can correct: floor(ecc codewords per block / 2).
int BlockCapacity(int version, encoder::EccLevel ecc);

}

#endif
