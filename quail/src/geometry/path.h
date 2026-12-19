/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_PATH_H_
#define QUAIL_GEOMETRY_PATH_H_

#include <cstddef>
#include <cstdint>
#include <vector>

namespace quail::geometry {

/// Fixed-point units per module (ADR 0006).
constexpr int32_t kUnit = 1024;

/// Cubic Bezier control offset for a quarter circle of radius `r`.
/// `r` must not be negative.
constexpr int32_t Kappa(int32_t r) {
  return static_cast<int32_t>(((static_cast<uint64_t>(r) * 36195U) + 32768U) >>
                              16U);
}

enum class Verb : uint8_t {
  kMove = 0,
  kLine = 1,
  kQuad = 2,
  kCubic = 3,
  kClose = 4,
};

/// Layer roles of the path IR (ADR 0006).
enum class LayerRole : uint8_t {
  kData = 0,
  kTiming = 1,
  kFinderFrame = 2,
  kFinderBall = 3,
  kAlignmentFrame = 4,
  kAlignmentBall = 5,
  kDecoration = 6,
  /// The silhouette outline (ADR 0021). Kept apart from the filled layers
  /// in `Geometry::outline`: it is never painted as part of the code.
  kOutline = 7,
  /// Decoration cells that cross the outline (ADR 0024, seamless fit):
  /// drawn like decoration but clipped to the outline, so any shape gets a
  /// smooth edge.
  kDecorationEdge = 8,
};

/// Roles of filled layers (all but kOutline).
constexpr int kLayerRoleCount = 7;

/// A sequence of subpaths in fixed-point units, filled even-odd.
class Path {
 public:
  /// Makes room for `subpaths` more subpaths of `verbs` verbs and `points`
  /// points each.
  void Reserve(std::size_t subpaths, std::size_t verbs, std::size_t points);
  /// Starts a subpath with group id `group`.
  void MoveTo(int32_t x, int32_t y, uint16_t group);
  /// Adds a line; a line to the current point is skipped.
  void LineTo(int32_t x, int32_t y);
  void CubicTo(int32_t x1, int32_t y1, int32_t x2, int32_t y2, int32_t x3,
               int32_t y3);
  void Close();

  [[nodiscard]] const std::vector<uint8_t>& verbs() const { return verbs_; }
  [[nodiscard]] const std::vector<int32_t>& points() const { return points_; }
  [[nodiscard]] const std::vector<uint16_t>& groups() const { return groups_; }
  [[nodiscard]] bool empty() const { return verbs_.empty(); }

  /// Rebuilds a path from serialized arrays without validation.
  static Path FromParts(std::vector<uint8_t> verbs, std::vector<int32_t> points,
                        std::vector<uint16_t> groups);

 private:
  std::vector<uint8_t> verbs_;
  std::vector<int32_t> points_;
  std::vector<uint16_t> groups_;
  int32_t x_ = 0;
  int32_t y_ = 0;
  int32_t start_x_ = 0;
  int32_t start_y_ = 0;
};

/// One filled layer.
struct Layer {
  LayerRole role = LayerRole::kData;
  Path path;
  /// Filled with the non-zero winding rule instead of even-odd (ADR 0025):
  /// overlapping subpaths, all drawn clockwise, form their union. Used by
  /// chain modules, whose dots and links overlap.
  bool nonzero = false;
  /// Each subpath's group id is a palette slot (ADR 0025): exports and
  /// painters colour it with that entry of a palette.
  bool palette = false;
};

/// The vector geometry of a styled symbol.
struct Geometry {
  int32_t width = 0;
  int32_t height = 0;
  std::vector<Layer> layers;
  /// The silhouette outline, empty for a square code without outer
  /// padding (ADR 0021).
  Path outline;
  /// Top-left module of the symbol when it is not centred on the canvas
  /// (ADR 0025, widest placement); -1 when it is centred.
  int32_t symbol_x = -1;
  int32_t symbol_y = -1;
};

}

#endif
