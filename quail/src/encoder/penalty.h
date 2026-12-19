/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ENCODER_PENALTY_H_
#define QUAIL_ENCODER_PENALTY_H_

#include <array>

#include "symbol_matrix.h"
#include "types.h"

namespace quail::encoder {

/// Penalty scores N1 + N2 + N3 + N4 of `matrix`, which holds unmasked
/// codewords, under each of the eight masks with the format information of
/// `ecc`, using the readings recorded in ADR 0005 rule 5.
std::array<int, 8> MaskPenalties(const Matrix& matrix, EccLevel ecc);

}

#endif
