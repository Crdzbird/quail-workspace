/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_SOLVER_LOGO_SOLVER_H_
#define QUAIL_SOLVER_LOGO_SOLVER_H_

#include <cstdint>
#include <vector>

#include "encoder/types.h"

namespace quail::solver {

/// Outline of a logo and its excavation.
enum class LogoShape : uint8_t { kRect = 0, kRoundedRect = 1, kCircle = 2 };

/// A logo in fixed-point units (1024 per module) relative to the top-left
/// corner of module (0, 0). For kCircle the diameter is min(width, height).
struct LogoRequest {
  int32_t center_x = 0;
  int32_t center_y = 0;
  int32_t width = 0;
  int32_t height = 0;
  LogoShape shape = LogoShape::kRect;
  int32_t corner_radius = 0;
  int32_t padding = 0;
  int32_t budget_numerator = 1;
  int32_t budget_denominator = 2;
  /// Keep alignment patterns under the logo: they are not excavated, stay
  /// drawn above the logo and the app clips its artwork out of their 5x5
  /// area. When false, any overlap with an alignment pattern is refused.
  bool keep_alignment = true;
  /// Where the artwork is visible (ADR 0031): artwork_width by
  /// artwork_height cells laid over the logo's box, non-zero where the
  /// artwork shows. When set, only modules within `padding` of a visible
  /// cell inside the shape are excavated; when null, the whole shape is.
  const uint8_t* artwork = nullptr;
  int32_t artwork_width = 0;
  int32_t artwork_height = 0;
};

/// Why a logo was refused.
enum class LogoVerdict : uint8_t {
  kFits = 0,
  kTouchesFunctionPatterns = 1,
  kExceedsBudget = 2,
  kInvalid = 3,
};

/// The solver's answer (ADR 0015).
struct LogoSolution {
  LogoVerdict verdict = LogoVerdict::kInvalid;
  /// One byte per module, 1 where the padded logo overlaps the module.
  std::vector<uint8_t> excavated;
  /// Most codewords touched in any one block, and the allowed count.
  int32_t worst_affected = 0;
  int32_t allowed = 0;
  /// Largest width and height of the same shape and aspect at the same
  /// centre that fits (0 when none does).
  int32_t max_width = 0;
  int32_t max_height = 0;
  /// Alignment pattern modules under the logo that were kept.
  int32_t kept_alignment = 0;
};

/// Checks `request` against the Reed-Solomon budget of a symbol of
/// `version` and `ecc`. Deterministic, integer arithmetic only.
LogoSolution SolveLogo(int version, encoder::EccLevel ecc,
                       const LogoRequest& request);

}

#endif
