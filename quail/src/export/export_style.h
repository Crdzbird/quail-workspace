/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_EXPORT_EXPORT_STYLE_H_
#define QUAIL_EXPORT_EXPORT_STYLE_H_

#include <array>
#include <cstdint>
#include <deque>
#include <string>
#include <vector>

#include "geometry/path.h"

namespace quail::exporter {

/// An 8-bit sRGB colour with alpha.
struct Rgba {
  uint8_t r = 0;
  uint8_t g = 0;
  uint8_t b = 0;
  uint8_t a = 255;
};

/// Whether two colours are equal.
constexpr bool operator==(const Rgba& x, const Rgba& y) {
  return x.r == y.r && x.g == y.g && x.b == y.b && x.a == y.a;
}

/// A linear gradient across the whole canvas (ADR 0028), laid out as
/// quail_flutter lays a gradient brush across a code's bounds.
struct Gradient {
  /// Bit (1 << role) set: layers of that role (0 to 6; the decoration edge
  /// counts as decoration) are filled with the gradient.
  uint32_t roles = 0;
  /// Direction in 1/65536 of a turn: 0 runs left to right, 16384 top to
  /// bottom.
  int32_t angle = 0;
  /// Colours from start to end; fewer than two means no gradient.
  std::vector<Rgba> colors;
  /// Offsets 0 to 65536, one per colour; empty spaces them evenly.
  std::vector<int32_t> stops;
};

/// Whether `gradient` fills the layers of `role`.
constexpr bool GradientFills(const Gradient& gradient,
                             geometry::LayerRole role) {
  return gradient.colors.size() >= 2 &&
         ((gradient.roles >> static_cast<uint32_t>(role)) & 1U) != 0;
}

/// Colours shared by the SVG and PDF exporters.
struct ExportStyle {
  /// Fill per layer role (index = geometry::LayerRole).
  std::array<Rgba, geometry::kLayerRoleCount> fills{};
  /// Background; alpha 0 means no background.
  Rgba background{.r = 255, .g = 255, .b = 255, .a = 255};
  /// Corner radius of the background in units (rounded-rectangle silhouette).
  int32_t background_radius = 0;
  /// Whether the background fills the silhouette outline when the geometry
  /// has one (ADR 0021).
  bool background_outline = true;
  /// Colours of the palette slots (ADR 0025): a layer tagged with slots
  /// fills each subpath with entry slot % size. Empty: every layer takes
  /// its role's fill.
  std::vector<Rgba> palette;
  /// A linear gradient for some layers; the SVG draws it, the PDF fills
  /// those layers with its first colour.
  Gradient gradient;
};

/// Layers grouped by fill colour, in first-seen order, so that each fill is
/// written as one path.
struct FillGroup {
  Rgba fill;
  std::vector<const geometry::Path*> paths;
  /// The group is filled with the non-zero rule (ADR 0025).
  bool nonzero = false;
  /// The group is filled with the style's gradient, `fill` being its first
  /// colour (ADR 0028).
  bool gradient = false;
};

/// The decoration edge layer of `geometry`, drawn clipped to the outline
/// with the decoration fill (ADR 0024), or null when there is none.
const geometry::Layer* EdgeLayer(const geometry::Geometry& geometry);

/// The fills of a geometry, ready to write.
struct Fills {
  /// Paths split by palette slot, which the groups point into.
  std::deque<geometry::Path> owned;
  /// Every layer but the decoration edge, grouped by fill in first-seen
  /// order.
  std::vector<FillGroup> groups;
  /// The decoration edge layer's fills, drawn clipped to the outline.
  std::vector<FillGroup> edge;
};

/// Groups the layers of `geometry` by their fill in `style`, splitting
/// palette layers by slot when `style` has a palette.
Fills GroupByFill(const geometry::Geometry& geometry, const ExportStyle& style);

/// The background as a path, or an empty path when it is transparent.
geometry::Path BackgroundPath(const geometry::Geometry& geometry,
                              const ExportStyle& style);

/// Writes `numerator / 10^decimals` without trailing zeros, for example
/// 9765625 with 10 decimals is "0.0009765625".
std::string FormatDecimal(int64_t numerator, int decimals);

}

#endif
