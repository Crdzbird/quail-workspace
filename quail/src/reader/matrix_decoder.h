/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_READER_MATRIX_DECODER_H_
#define QUAIL_READER_MATRIX_DECODER_H_

#include <cstdint>
#include <span>
#include <vector>

#include "encoder/types.h"

namespace quail::reader {

/// The corrected content of a sampled symbol.
struct MatrixResult {
  int version = 0;
  encoder::EccLevel ecc = encoder::EccLevel::kLow;
  int mask = 0;
  /// Data codewords after Reed-Solomon correction.
  std::vector<uint8_t> data;
  /// Symbols corrected in the worst block, and that block's ECC length.
  int worst_used = 0;
  int worst_ecc = 1;
};

/// The 15 bits of format information nearest to `read` (distance at most
/// 3), or false.
bool DecodeFormat(uint32_t read, encoder::EccLevel& ecc, int& mask);

/// The version whose 18-bit word is nearest to `read` (distance at most
/// 3), or 0.
int DecodeVersion(uint32_t read);

/// Decodes a `size` x `size` bit matrix (one byte per module, 1 dark):
/// format and version information, unmasking, de-interleaving and
/// Reed-Solomon correction of every block (ADR 0003). `hidden` (empty, or
/// one byte per module) marks modules the caller knows are covered; their
/// codewords are corrected as erasures. False unless every block corrects.
bool DecodeMatrix(std::span<const uint8_t> modules, int size,
                  std::span<const uint8_t> hidden, MatrixResult& out);

}

#endif
