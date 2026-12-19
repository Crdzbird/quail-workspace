/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_RIBBON_H_
#define QUAIL_GEOMETRY_RIBBON_H_

#include <cstddef>
#include <cstdint>
#include <vector>

#include "geometry/path.h"
#include "geometry/pattern_canvas.h"
#include "geometry/style.h"

namespace quail::geometry {

/// Spacing of the samples along a line, in units.
inline constexpr int64_t kSampleStep = kUnit / 8;

/// One point of a line. `delta` is the distance to the next line along
/// the unit direction (cross_x, cross_y), in Q30.
struct LineSample {
  int64_t x;
  int64_t y;
  int64_t delta;
  int64_t cross_x;
  int64_t cross_y;
};

/// Turns lines into ribbons (ADR 0029): closed shapes whose width follows
/// the modules under the line. Parts over the symbol go to one path and
/// parts over decoration to another; nothing is drawn over free cells.
class RibbonSink {
 public:
  RibbonSink(const PatternSpec& spec, const PatternCanvas& canvas, Path& symbol,
             Path& decoration)
      : spec_(&spec),
        canvas_(&canvas),
        symbol_(&symbol),
        decoration_(&decoration) {}

  /// Adds one line given by samples kSampleStep apart.
  void Add(const std::vector<LineSample>& line);

 private:
  /// The two sides of a ribbon at one sample, and its half width.
  struct Sides {
    int64_t lx;
    int64_t ly;
    int64_t rx;
    int64_t ry;
    int64_t half;
  };

  [[nodiscard]] Sides SidesAt(const std::vector<LineSample>& line,
                              std::size_t i) const;

  /// Whether one segment on each side of the ribbon, from sample `from` to
  /// sample `to`, stays close to every sample between.
  [[nodiscard]] bool Straight(std::size_t from, std::size_t to) const;

  /// Closes the ribbon collected over `area` and starts a new one.
  void Flush(int64_t area);

  const PatternSpec* spec_;
  const PatternCanvas* canvas_;
  Path* symbol_;
  Path* decoration_;
  /// The ribbon being collected.
  std::vector<Sides> run_;
  /// The samples of a ribbon that stay corners of its shape.
  std::vector<Sides> kept_;
};

}

#endif
