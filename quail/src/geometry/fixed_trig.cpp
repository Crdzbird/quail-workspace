/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/fixed_trig.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <numbers>

namespace quail::geometry {
namespace {

constexpr std::size_t kSteps = 1024;

constexpr double SinSeries(double x) {
  double term = x;
  double sum = x;
  for (int n = 1; n < 12; ++n) {
    term *= -x * x / static_cast<double>((2 * n) * ((2 * n) + 1));
    sum += term;
  }
  return sum;
}

constexpr std::array<int32_t, kSteps + 2> MakeQuarter() {
  std::array<int32_t, kSteps + 2> table{};
  for (std::size_t i = 0; i <= kSteps; ++i) {
    const double x =
        std::numbers::pi / 2 * static_cast<double>(i) / double{kSteps};
    const auto twice = static_cast<int64_t>(
        (2 * SinSeries(x) * static_cast<double>(kOneQ30)) + 1);
    table.at(i) = static_cast<int32_t>(twice / 2);
  }
  return table;
}

}

constexpr std::array<int32_t, kSteps + 2> kQuarterSine = MakeQuarter();

}
