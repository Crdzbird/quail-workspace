/* SPDX-License-Identifier: Apache-2.0 */
#include "analyzer/envelope.h"

#include <algorithm>
#include <cstdint>

#include "geometry/style.h"

namespace quail::analyzer {
namespace {

using geometry::EyeShape;
using geometry::ModuleShape;

bool ModuleInside(const geometry::ModuleStyle& style) {
  switch (style.shape) {
    case ModuleShape::kConnected:
    case ModuleShape::kLiquid:
      return true;
    case ModuleShape::kBarsHorizontal:
    case ModuleShape::kBarsVertical:
      return style.scale >= kEnvelopeMinBarScale;
    case ModuleShape::kChain:
    case ModuleShape::kChainFull:
      return style.scale >= kEnvelopeMinChainScale &&
             style.scale <= kEnvelopeMaxChainScale;
    case ModuleShape::kSquare:
    case ModuleShape::kRounded:
    case ModuleShape::kCircle:
    case ModuleShape::kDiamond:
      return style.scale >= kEnvelopeMinScale;
  }
  return false;
}

bool PatternInside(const geometry::PatternSpec& p) {
  if (p.light > kEnvelopeMaxPatternLight) {
    return false;
  }
  if (p.style == geometry::PatternStyle::kHalftone) {
    const int32_t max =
        p.patterned_finders ? kEnvelopeMaxDotPitch : kEnvelopeMaxDotPitchSolid;
    return p.dark >= kEnvelopeMinDotDark && p.pitch <= max;
  }
  return !p.patterned_finders && p.pitch <= kEnvelopeMaxLinePitch &&
         p.dark >= kEnvelopeMinLineDark;
}

bool FinderInside(const geometry::EyeStyle& frame,
                  const geometry::EyeStyle& ball) {
  const bool ball_inside =
      ball.shape == EyeShape::kSquare || ball.shape == EyeShape::kRounded ||
      ball.shape == EyeShape::kCircle || ball.shape == EyeShape::kSquircle;
  const bool frame_inside = frame.shape == EyeShape::kSquare ||
                            frame.shape == EyeShape::kSquircle ||
                            (frame.shape == EyeShape::kRounded &&
                             std::ranges::all_of(frame.radii, [](int32_t r) {
                               return r <= kEnvelopeMaxFrameRadius;
                             }));
  return frame_inside && ball_inside;
}

/// Alignment patterns: any drawn shape of ADR 0022 and the squircle; the
/// other ADR 0030 shapes stay outside (`benchmarks/eyes-0030.md`).
bool AlignmentInside(const geometry::EyeStyle& frame,
                     const geometry::EyeStyle& ball) {
  const bool drawn =
      frame.shape != EyeShape::kAsData && ball.shape != EyeShape::kAsData;
  const bool added =
      frame.shape >= EyeShape::kFlower || ball.shape >= EyeShape::kFlower;
  return drawn && !added;
}

uint32_t Bit(bool violated, uint32_t v) { return violated ? v : 0U; }

}

uint32_t CheckEnvelope(const geometry::GeometryOptions& options,
                       const EnvelopeInput& input) {
  uint32_t out = 0;
  const bool patterned = options.pattern.style != geometry::PatternStyle::kNone;
  out |= Bit(
      patterned ? !PatternInside(options.pattern) : !ModuleInside(options.data),
      kViolationDataShape);
  out |= Bit(!options.timing_as_data && !ModuleInside(options.timing),
             kViolationTimingShape);
  out |= Bit(!FinderInside(options.finder_frame, options.finder_ball),
             kViolationFinderShape);
  out |= Bit(!AlignmentInside(options.alignment_frame, options.alignment_ball),
             kViolationAlignmentShape);
  const bool seamless =
      options.silhouette.fit == geometry::SilhouetteFit::kSeamless &&
      options.silhouette.kind != geometry::SilhouetteKind::kSquare;
  out |= Bit(!seamless && options.quiet_zone < kEnvelopeMinQuietZone,
             kViolationQuietZone);
  out |= Bit(input.logo == LogoFit::kBeyondBudget, kViolationLogo);
  out |= Bit(
      input.contrast_milli != 0 && input.contrast_milli < kEnvelopeMinContrast,
      kViolationContrast);
  out |= Bit(input.module_pixels_milli != 0 &&
                 input.module_pixels_milli < kEnvelopeMinModulePixels,
             kViolationModulePixels);
  out |= Bit(input.inverted, kViolationInverted);
  out |= Bit(input.unmeasured, kViolationUnmeasured);
  return out;
}

}
