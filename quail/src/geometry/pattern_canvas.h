/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_PATTERN_CANVAS_H_
#define QUAIL_GEOMETRY_PATTERN_CANVAS_H_

#include <cstdint>
#include <vector>

#include "geometry/path.h"
#include "geometry/style.h"

namespace quail::geometry {

/// One in the Q10 fixed point of shares and darkness.
inline constexpr int64_t kOneQ10 = 1024;

/// Where a pattern draws (ADR 0029), one byte per canvas cell, row-major.
struct PatternCanvas {
  int32_t cells = 0;
  /// 0: nothing is drawn; 1: the symbol (data layer); 2: decoration
  /// around it (the decoration edge layer, clipped to the outline).
  std::vector<uint8_t> area;
  /// 1 where the cell is dark.
  std::vector<uint8_t> ink;
  /// Centre of the symbol, in units.
  int64_t cx = 0;
  int64_t cy = 0;
};

/// The whole part of the square root of `v`, 0 for negative values.
int64_t ISqrt(int64_t v);

/// The cell that holds coordinate `v` in units, rounded down.
int64_t FloorCell(int64_t v);

/// What `canvas.area` says about cell (x, y); 0 outside the canvas.
int64_t AreaOfCell(const PatternCanvas& canvas, int64_t x, int64_t y);

/// What `canvas.area` says about the point (x, y) in units.
int64_t AreaAt(const PatternCanvas& canvas, int64_t x, int64_t y);

/// How dark the point (x, y) in units is, in Q10: the module's own colour,
/// eased towards its neighbours near its edges.
int64_t Darkness(const PatternCanvas& canvas, int64_t x, int64_t y);

/// The share of the line spacing `spec` covers at `darkness`, in
/// thousandths.
int64_t Cover(const PatternSpec& spec, int64_t darkness);

}

#endif
