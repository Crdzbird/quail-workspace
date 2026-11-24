/* SPDX-License-Identifier: Apache-2.0 */
#include "export/export_style.h"

#include <cstddef>
#include <deque>
#include <utility>
#include <vector>

#include "geometry/palette.h"
#include "geometry/shapes.h"

namespace quail::exporter {

namespace {

void AddFill(std::vector<FillGroup>& groups, const Rgba& fill,
             const geometry::Path* path, bool nonzero, bool gradient = false) {
  for (FillGroup& group : groups) {
    if (group.fill == fill && group.nonzero == nonzero &&
        group.gradient == gradient) {
      group.paths.push_back(path);
      return;
    }
  }
  groups.push_back({
      .fill = fill,
      .paths = {path},
      .nonzero = nonzero,
      .gradient = gradient,
  });
}

void AddLayerFills(std::vector<FillGroup>& groups,
                   std::deque<geometry::Path>& owned,
                   const geometry::Layer& layer, geometry::LayerRole role,
                   const ExportStyle& style) {
  if (!layer.palette || style.palette.empty()) {
    const bool gradient = GradientFills(style.gradient, role);
    AddFill(groups,
            gradient ? style.gradient.colors.front()
                     : style.fills.at(static_cast<std::size_t>(role)),
            &layer.path, layer.nonzero, gradient);
    return;
  }
  std::vector<geometry::Path> slots = geometry::SplitByGroup(layer.path);
  for (std::size_t slot = 0; slot < slots.size(); ++slot) {
    if (slots[slot].empty()) {
      continue;
    }
    owned.push_back(std::move(slots[slot]));
    AddFill(groups, style.palette[slot % style.palette.size()], &owned.back(),
            layer.nonzero);
  }
}

}

Fills GroupByFill(const geometry::Geometry& geometry,
                  const ExportStyle& style) {
  Fills fills;
  for (const auto& layer : geometry.layers) {
    const bool edge = layer.role == geometry::LayerRole::kDecorationEdge;
    const auto role = edge ? geometry::LayerRole::kDecoration : layer.role;
    AddLayerFills(edge ? fills.edge : fills.groups, fills.owned, layer, role,
                  style);
  }
  return fills;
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
