/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_FIXED_TRIG_H_
#define QUAIL_GEOMETRY_FIXED_TRIG_H_

#include <cstdint>

namespace quail::geometry {

/// Angles in 1/65536 of a turn; 0 points along +x and angles grow towards
/// +y.
constexpr int32_t kTurn = 65536;

/// One in Q30 fixed point.
constexpr int64_t kOneQ30 = 1073741824;

/// The sine of `angle` (any integer, taken modulo a turn) as a Q30
/// fixed-point value, from a table built at compile time, so every
/// platform gets the same integers (ADR 0026).
int64_t SinQ30(int32_t angle);

/// The cosine of `angle`, as SinQ30.
int64_t CosQ30(int32_t angle);

/// `value / 2^30` rounded half away from zero.
int64_t RoundQ30(int64_t value);

}

#endif
