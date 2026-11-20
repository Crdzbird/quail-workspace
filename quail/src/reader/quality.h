/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_READER_QUALITY_H_
#define QUAIL_READER_QUALITY_H_

#include "ImageView.h"

namespace quail::reader {

/// Image quality of a frame (R18, ADR 0018), measured on at most about
/// 250,000 evenly spaced pixels.
struct Quality {
  /// Mean squared 4-neighbour Laplacian over the squared contrast, so it
  /// does not fall with light level; low is blurry.
  double sharpness = 0;
  /// Spread between the 5th and 95th luminance percentiles, 0 to 255.
  double contrast = 0;
  /// Mean luminance, 0 to 255.
  double brightness = 0;
  /// Share of 16-pixel tiles whose mean is 245 or more: washed-out areas,
  /// robust to sensor noise; 0 to 1.
  double glare = 0;
};

/// Measures `view`.
Quality Measure(const ZXing::ImageView& view);

}

#endif
