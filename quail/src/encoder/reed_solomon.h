/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ENCODER_REED_SOLOMON_H_
#define QUAIL_ENCODER_REED_SOLOMON_H_

#include <cstdint>
#include <span>
#include <vector>

namespace quail::encoder {

/// Multiplies two elements of GF(2^8) with the QR field polynomial 0x11D.
uint8_t GfMultiply(uint8_t a, uint8_t b);

/// Generator polynomial of the given degree, highest-order coefficient
/// omitted (it is always 1), as used by ISO/IEC 18004:2015 Annex A.
std::vector<uint8_t> GeneratorPolynomial(int degree);

/// Error correction codewords of `data` for the given generator.
std::vector<uint8_t> Remainder(std::span<const uint8_t> data,
                               std::span<const uint8_t> generator);

}

#endif
