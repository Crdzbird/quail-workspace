/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ENCODER_PENALTY_H_
#define QUAIL_ENCODER_PENALTY_H_

#include "symbol_matrix.h"

namespace quail::encoder {

/// Penalty score N1 + N2 + N3 + N4 of the symbol as drawn, using the
/// readings recorded in ADR 0005 rule 5.
int Penalty(const Matrix& matrix);

}

#endif
