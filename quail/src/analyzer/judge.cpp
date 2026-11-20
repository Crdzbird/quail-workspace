/* SPDX-License-Identifier: Apache-2.0 */
#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>

#include "analyzer/analyzer.h"

namespace quail::analyzer {

std::array<Threshold, kCheckCount> DefaultThresholds() {
  return std::array<Threshold, kCheckCount>{
      Threshold{.ideal = 0, .warn = 500, .fail = 1001},
      Threshold{.ideal = 275, .warn = 885, .fail = 1001},
      Threshold{.ideal = 250, .warn = 1000, .fail = 1001},
      Threshold{.ideal = 363, .warn = 800, .fail = 801},
      Threshold{.ideal = 0, .warn = 3, .fail = 4},
      Threshold{.ideal = 4000, .warn = 1000, .fail = -1},
      Threshold{.ideal = 1000, .warn = 473, .fail = 118},
  };
}

int32_t Margin(int32_t value, const Threshold& threshold) {
  int64_t v = value;
  int64_t ideal = threshold.ideal;
  int64_t warn = threshold.warn;
  int64_t fail = threshold.fail;
  if (ideal > fail) {
    v = -v;
    ideal = -ideal;
    warn = -warn;
    fail = -fail;
  }
  if (v <= ideal) {
    return 1000;
  }
  if (v <= warn) {
    return static_cast<int32_t>(500 + ((500 * (warn - v)) / (warn - ideal)));
  }
  if (v < fail) {
    return static_cast<int32_t>(
        std::max<int64_t>(1, (500 * (fail - v)) / (fail - warn)));
  }
  return 0;
}

Analysis Judge(const Measurements& measurements,
               const std::array<Threshold, kCheckCount>& thresholds) {
  Analysis out;
  out.measurements = measurements;
  int32_t smallest = 1000;
  for (std::size_t i = 0; i < out.checks.size(); ++i) {
    const int32_t value = measurements.values.at(i);
    const int32_t margin = Margin(value, thresholds.at(i));
    out.checks.at(i) = {
        .value = value,
        .threshold = thresholds.at(i),
        .margin = margin,
    };
    smallest = std::min(smallest, margin);
  }
  out.score = smallest == 0 ? 0 : std::max(1, smallest / 10);
  out.verdict = Verdict::kOk;
  if (smallest < 500) {
    out.verdict = Verdict::kRisky;
  }
  if (smallest == 0) {
    out.verdict = Verdict::kFailing;
  }
  return out;
}

}
