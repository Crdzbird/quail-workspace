/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_FIXED_TRIG_H_
#define QUAIL_GEOMETRY_FIXED_TRIG_H_

#include <array>
#include <cstdint>

namespace quail::geometry {

/// Angles in 1/65536 of a turn; 0 points along +x and angles grow towards
/// +y.
constexpr int32_t kTurn = 65536;

/// One in Q30 fixed point.
constexpr int64_t kOneQ30 = 1073741824;

/// The sine of the first quarter turn in 1024 steps as Q30 integers, built
/// at compile time, so every platform gets the same values (ADR 0026). One
/// spare entry lets the last step be interpolated like the others.
extern const std::array<int32_t, 1026> kQuarterSine;

/// The sine of `angle` (any integer, taken modulo a turn) as a Q30
/// fixed-point value, interpolated between the steps of kQuarterSine.
inline int64_t SinQ30(int32_t angle) {
  constexpr uint32_t kQuarter = uint32_t{kTurn} / 4;
  constexpr uint32_t kPerStep = kQuarter / 1024;
  const auto turn = static_cast<uint32_t>(angle) % uint32_t{kTurn};
  const uint32_t into = turn % kQuarter;
  const uint32_t f = (turn & kQuarter) != 0 ? kQuarter - into : into;
  const int64_t base = kQuarterSine[f / kPerStep];
  const int64_t rise = kQuarterSine[(f / kPerStep) + 1] - base;
  const int64_t sine = base + ((rise * int64_t{f % kPerStep}) / kPerStep);
  return turn < 2 * kQuarter ? sine : -sine;
}

/// The cosine of `angle`, as SinQ30.
inline int64_t CosQ30(int32_t angle) {
  return SinQ30(static_cast<int32_t>(static_cast<uint32_t>(angle) +
                                     (uint32_t{kTurn} / 4)));
}

/// `value / 2^30` rounded half away from zero.
inline int64_t RoundQ30(int64_t value) {
  constexpr int64_t kHalf = kOneQ30 / 2;
  return (value + (value >= 0 ? kHalf : -kHalf)) / kOneQ30;
}

}

#endif
