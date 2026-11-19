/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_READER_RS_DECODER_H_
#define QUAIL_READER_RS_DECODER_H_

#include <cstdint>
#include <span>

namespace quail::reader {

/// Corrects one QR Reed-Solomon block in place (GF(256), polynomial 0x11D,
/// generator roots alpha^0 to alpha^(ecc - 1)). `block` is the data
/// codewords followed by `ecc` error correction codewords; `erasures` are
/// positions known to be unreliable. Returns the number of corrected
/// symbols (errors plus erasures), or -1 when the block cannot be
/// corrected, which happens when 2 * errors + erasures > ecc.
int RsCorrect(std::span<uint8_t> block, int ecc, std::span<const int> erasures);

}

#endif
