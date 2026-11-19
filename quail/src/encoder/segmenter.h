/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ENCODER_SEGMENTER_H_
#define QUAIL_ENCODER_SEGMENTER_H_

#include <span>
#include <vector>

#include "types.h"
#include "utf8.h"

namespace quail::encoder {

/// Splits text into numeric, alphanumeric and byte segments with the lowest
/// estimated bit cost for the version group of `version` (ADR 0005 rule 1).
/// `bytes` is the UTF-8 text and `points` its decoded code points.
std::vector<Segment> SegmentOptimally(std::span<const uint8_t> bytes,
                                      std::span<const CodePoint> points,
                                      int version);

}

#endif
