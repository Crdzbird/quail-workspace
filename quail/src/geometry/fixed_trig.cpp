/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/fixed_trig.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <numbers>

namespace quail::geometry {
namespace {

constexpr std::size_t kSteps = 1024;
constexpr int32_t kQuarter = kTurn / 4;
constexpr int32_t kSub = kQuarter / static_cast<int32_t>(kSteps);
constexpr int64_t kOne = kOneQ30;

constexpr double SinSeries(double x) {
  double term = x;
  double sum = x;
  for (int n = 1; n < 12; ++n) {
    term *= -x * x / static_cast<double>((2 * n) * ((2 * n) + 1));
    sum += term;
  }
  return sum;
}

constexpr std::array<int32_t, kSteps + 1> MakeQuarter() {
  std::array<int32_t, kSteps + 1> table{};
  for (std::size_t i = 0; i <= kSteps; ++i) {
    const double x =
        std::numbers::pi / 2 * static_cast<double>(i) / double{kSteps};
    const auto twice = static_cast<int64_t>(
        (2 * SinSeries(x) * static_cast<double>(kOne)) + 1);
    table.at(i) = static_cast<int32_t>(twice / 2);
  }
  return table;
}

constexpr std::array<int32_t, kSteps + 1> kQuarterSine = MakeQuarter();

int64_t QuarterSine(int32_t f) {
  const auto i = static_cast<std::size_t>(f / kSub);
  const int64_t frac = f % kSub;
  const int64_t base = kQuarterSine.at(i);
  if (frac == 0) {
    return base;
  }
  return base + (((kQuarterSine.at(i + 1) - base) * frac) / kSub);
}

}

int64_t SinQ30(int32_t angle) {
  const int32_t a = ((angle % kTurn) + kTurn) % kTurn;
  const int32_t quadrant = a / kQuarter;
  const int32_t f = a % kQuarter;
  switch (quadrant) {
    case 0:
      return QuarterSine(f);
    case 1:
      return QuarterSine(kQuarter - f);
    case 2:
      return -QuarterSine(f);
    default:
      return -QuarterSine(kQuarter - f);
  }
}

int64_t CosQ30(int32_t angle) { return SinQ30(angle + kQuarter); }

int64_t RoundQ30(int64_t value) {
  return value >= 0 ? (value + (kOne / 2)) / kOne
                    : -((-value + (kOne / 2)) / kOne);
}

}
