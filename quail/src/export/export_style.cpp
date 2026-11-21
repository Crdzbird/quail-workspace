/* SPDX-License-Identifier: Apache-2.0 */
#include "export/export_style.h"

#include <cstddef>

#include "geometry/shapes.h"

namespace quail::exporter {

std::vector<FillGroup> GroupByFill(const geometry::Geometry& geometry,
                                   const ExportStyle& style) {
  std::vector<FillGroup> groups;
  for (const auto& layer : geometry.layers) {
    if (layer.role == geometry::LayerRole::kDecorationEdge) {
      continue;
    }
    const Rgba fill = style.fills.at(static_cast<std::size_t>(layer.role));
    bool added = false;
    for (FillGroup& group : groups) {
      if (!added && group.fill == fill && group.nonzero == layer.nonzero) {
        group.paths.push_back(&layer.path);
        added = true;
      }
    }
    if (!added) {
      groups.push_back(
          {.fill = fill, .paths = {&layer.path}, .nonzero = layer.nonzero});
    }
  }
  return groups;
}

const geometry::Layer* EdgeLayer(const geometry::Geometry& geometry) {
  if (geometry.outline.empty()) {
    return nullptr;
  }
  for (const auto& layer : geometry.layers) {
    if (layer.role == geometry::LayerRole::kDecorationEdge) {
      return &layer;
    }
  }
  return nullptr;
}

geometry::Path BackgroundPath(const geometry::Geometry& geometry,
                              const ExportStyle& style) {
  geometry::Path path;
  if (style.background.a == 0) {
    return path;
  }
  if (style.background_outline && !geometry.outline.empty()) {
    return geometry.outline;
  }
  const int32_t r = style.background_radius;
  geometry::AddRoundedRect(path, 0, 0, geometry.width, geometry.height,
                           {r, r, r, r}, 0);
  return path;
}

std::string FormatDecimal(int64_t numerator, int decimals) {
  const bool negative = numerator < 0;
  uint64_t const value = negative ? static_cast<uint64_t>(-numerator)
                                  : static_cast<uint64_t>(numerator);
  uint64_t scale = 1;
  for (int i = 0; i < decimals; ++i) {
    scale *= 10;
  }
  std::string out = negative ? "-" : "";
  out += std::to_string(value / scale);
  uint64_t fraction = value % scale;
  if (fraction == 0) {
    return out;
  }
  std::string digits(static_cast<std::size_t>(decimals), '0');
  for (int i = decimals - 1; i >= 0; --i) {
    digits[static_cast<std::size_t>(i)] =
        static_cast<char>('0' + (fraction % 10));
    fraction /= 10;
  }
  while (!digits.empty() && digits.back() == '0') {
    digits.pop_back();
  }
  return out + "." + digits;
}

}
