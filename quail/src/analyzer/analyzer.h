/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ANALYZER_ANALYZER_H_
#define QUAIL_ANALYZER_ANALYZER_H_

#include <array>
#include <cstdint>
#include <span>

#include "encoder/types.h"
#include "geometry/path.h"

namespace quail::analyzer {

/// What the analyzer checks (ADR 0022).
enum class Check : uint8_t {
  /// Worst block's erroneous codewords in permille of its capacity.
  kCodewords = 0,
  /// Worst 1:1:3:1:1 deviation over the finders, permille (1000 broken).
  kFinders = 1,
  /// Worst run deviation of the timing patterns, permille.
  kTiming = 2,
  /// Worst 1:1:1 deviation of the alignment patterns, permille.
  kAlignment = 3,
  /// Wrong modules in the better copy of format or version information.
  kFormat = 4,
  /// Light margin outside the symbol around its finder patterns, in
  /// permille of a module, up to 4000 (ADR 0024).
  kQuietZone = 5,
  /// Mean dark coverage of dark data modules, permille of the cell.
  kInk = 6,
};

/// Number of checks.
constexpr int kCheckCount = 7;

/// Pixels per module the geometry is rasterized at for measuring.
constexpr int32_t kAnalysisPixels = 8;

/// Risk flag: the measured light margin is under the ISO/IEC 18004 four
/// modules.
inline constexpr uint32_t kFlagQuietZoneBelowIso = 1U << 0U;

/// Risk flag: data modules are hidden (logo excavation).
inline constexpr uint32_t kFlagHiddenModules = 1U << 1U;

/// Risk flag: the geometry has a silhouette outline.
inline constexpr uint32_t kFlagOutline = 1U << 2U;

/// Raw measurements of a drawn symbol.
struct Measurements {
  std::array<int32_t, kCheckCount> values{};
  /// Data modules whose centre reads the wrong colour.
  int32_t wrong_modules = 0;
  /// Data modules hidden by the excavation mask.
  int32_t hidden_modules = 0;
  uint32_t flags = 0;
};

/// Where a check is ideal, where it starts to warn and where it fails. A
/// check is lower-is-better when `ideal` is below `fail`.
struct Threshold {
  int32_t ideal = 0;
  int32_t warn = 0;
  int32_t fail = 0;
};

/// The analyzer's verdict.
enum class Verdict : uint8_t { kOk = 0, kRisky = 1, kFailing = 2 };

/// One judged check: the measured value, its threshold and a margin from 0
/// (at or past `fail`) through 500 (at `warn`) to 1000 (at `ideal`).
struct CheckResult {
  int32_t value = 0;
  Threshold threshold;
  int32_t margin = 0;
};

/// The judged analysis.
struct Analysis {
  std::array<CheckResult, kCheckCount> checks{};
  Measurements measurements;
  /// 0 to 100: a tenth of the smallest margin, at least 1 unless a check
  /// fails.
  int32_t score = 0;
  Verdict verdict = Verdict::kFailing;
};

/// Measures `geometry`, built from `code` with the excavation `hidden`
/// (empty, or one byte per module). Integer arithmetic only. Returns false
/// when the inputs do not fit together.
bool Measure(const encoder::QrCode& code, std::span<const uint8_t> hidden,
             const geometry::Geometry& geometry, Measurements& out);

/// The thresholds calibrated on the regression suite (ADR 0022).
std::array<Threshold, kCheckCount> DefaultThresholds();

/// The margin of `value` under `threshold`, 0 to 1000; 0 only at or past
/// `fail`.
int32_t Margin(int32_t value, const Threshold& threshold);

/// Judges `measurements` with `thresholds`.
Analysis Judge(const Measurements& measurements,
               const std::array<Threshold, kCheckCount>& thresholds);

}

#endif
