/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ANALYZER_ENVELOPE_H_
#define QUAIL_ANALYZER_ENVELOPE_H_

#include <cstdint>

#include "geometry/style.h"

namespace quail::analyzer {

/// Violation bit (ADR 0022): a per-module data shape is drawn smaller than
/// the envelope allows.
inline constexpr uint32_t kViolationDataShape = 1U << 0U;

/// The timing pattern style is outside the envelope.
inline constexpr uint32_t kViolationTimingShape = 1U << 1U;

/// The finder frame and ball pair is outside the envelope.
inline constexpr uint32_t kViolationFinderShape = 1U << 2U;

/// The alignment frame or ball is drawn as data.
inline constexpr uint32_t kViolationAlignmentShape = 1U << 3U;

/// The quiet zone is under the envelope's minimum.
inline constexpr uint32_t kViolationQuietZone = 1U << 4U;

/// The logo exceeds the envelope's share of the error correction.
inline constexpr uint32_t kViolationLogo = 1U << 5U;

/// The worst contrast is under the envelope's minimum.
inline constexpr uint32_t kViolationContrast = 1U << 6U;

/// The drawn module size is under the envelope's minimum.
inline constexpr uint32_t kViolationModulePixels = 1U << 7U;

/// Light modules on a dark background.
inline constexpr uint32_t kViolationInverted = 1U << 8U;

/// A brush whose contrast cannot be measured, such as a shader.
inline constexpr uint32_t kViolationUnmeasured = 1U << 9U;

/// Whether the style has a logo and how it fits.
enum class LogoFit : uint8_t {
  kNone = 0,
  /// The solver accepts it with a budget of at most one half.
  kWithinBudget = 1,
  /// Any other logo.
  kBeyondBudget = 2,
};

/// What the envelope is checked against. Zero for `contrast_milli` or
/// `module_pixels_milli` means not known; that bound is then not checked.
struct EnvelopeInput {
  LogoFit logo = LogoFit::kNone;
  /// Worst WCAG contrast ratio times 1000.
  int32_t contrast_milli = 0;
  /// Drawn device pixels per module times 1000.
  int32_t module_pixels_milli = 0;
  bool inverted = false;
  bool unmeasured = false;
};

/// Smallest per-module shape scale inside the envelope, in units.
constexpr int32_t kEnvelopeMinScale = (geometry::kUnit * 8) / 10;

/// Smallest bar thickness inside the envelope, in units (ADR 0025).
constexpr int32_t kEnvelopeMinBarScale = geometry::kUnit / 2;

/// Chain link widths inside the envelope, in units (ADR 0025): thinner
/// links lose codes, thicker ones cover light module centres.
constexpr int32_t kEnvelopeMinChainScale = (geometry::kUnit * 6) / 10;
constexpr int32_t kEnvelopeMaxChainScale = (geometry::kUnit * 8) / 10;

/// Pattern styles (ADR 0029): line styles at most a quarter module apart
/// with dark modules filled (1050 thousandths or more) and solid finders;
/// halftone dots with dark coverage of 900 or more, at most a third of a
/// module apart, or half a module with solid finders. Light coverage at
/// most 120 thousandths. Measured in benchmarks/patterns-0029.md.
constexpr int32_t kEnvelopeMaxLinePitch = geometry::kUnit / 4;
constexpr int32_t kEnvelopeMinLineDark = 1050;
constexpr int32_t kEnvelopeMaxDotPitch = geometry::kUnit / 3;
constexpr int32_t kEnvelopeMaxDotPitchSolid = geometry::kUnit / 2;
constexpr int32_t kEnvelopeMinDotDark = 900;
constexpr int32_t kEnvelopeMaxPatternLight = 120;

/// Largest finder frame corner radius inside the envelope, in units.
constexpr int32_t kEnvelopeMaxFrameRadius = (geometry::kUnit * 3) / 2;

/// Smallest quiet zone inside the envelope, in modules.
constexpr int32_t kEnvelopeMinQuietZone = 2;

/// Smallest worst-case contrast ratio inside the envelope, times 1000.
constexpr int32_t kEnvelopeMinContrast = 3000;

/// Smallest drawn module size inside the envelope, pixels times 1000.
constexpr int32_t kEnvelopeMinModulePixels = 3000;

/// The violations of `options` with `input`; 0 means inside the envelope.
uint32_t CheckEnvelope(const geometry::GeometryOptions& options,
                       const EnvelopeInput& input);

}

#endif
