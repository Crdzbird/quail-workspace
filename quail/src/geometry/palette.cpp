/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/palette.h"

#include <cstddef>
#include <cstdint>
#include <utility>
#include <vector>

namespace quail::geometry {
namespace {

std::size_t PointCount(uint8_t verb) {
  switch (static_cast<Verb>(verb)) {
    case Verb::kMove:
    case Verb::kLine:
      return 1;
    case Verb::kQuad:
      return 2;
    case Verb::kCubic:
      return 3;
    case Verb::kClose:
      return 0;
  }
  return 0;
}

uint32_t Slot(uint32_t seed, int32_t x, int32_t y, int32_t size) {
  uint32_t h = seed ^ (static_cast<uint32_t>(x) * 0x9E3779B1U) ^
               (static_cast<uint32_t>(y) * 0x85EBCA77U);
  h ^= h >> 16U;
  h *= 0x85EBCA6BU;
  h ^= h >> 13U;
  h *= 0xC2B2AE35U;
  h ^= h >> 16U;
  return h % static_cast<uint32_t>(size);
}

struct Parts {
  std::vector<uint8_t> verbs;
  std::vector<int32_t> points;
  std::vector<uint16_t> groups;
};

}

void TagPalette(Path& path, int32_t size, uint32_t seed) {
  if (size <= 0) {
    return;
  }
  std::vector<uint16_t> groups;
  groups.reserve(path.groups().size());
  const auto& points = path.points();
  std::size_t p = 0;
  for (const uint8_t verb : path.verbs()) {
    if (static_cast<Verb>(verb) == Verb::kMove) {
      groups.push_back(
          static_cast<uint16_t>(Slot(seed, points[p], points[p + 1], size)));
    }
    p += 2 * PointCount(verb);
  }
  path = Path::FromParts(path.verbs(), path.points(), std::move(groups));
}

std::vector<Path> SplitByGroup(const Path& path) {
  std::vector<Parts> parts;
  const auto& points = path.points();
  std::size_t p = 0;
  std::size_t subpath = 0;
  std::size_t group = 0;
  for (const uint8_t verb : path.verbs()) {
    if (static_cast<Verb>(verb) == Verb::kMove) {
      group = path.groups()[subpath++];
      if (parts.size() <= group) {
        parts.resize(group + 1);
      }
      parts[group].groups.push_back(static_cast<uint16_t>(group));
    }
    const std::size_t n = 2 * PointCount(verb);
    parts[group].verbs.push_back(verb);
    parts[group].points.insert(
        parts[group].points.end(),
        points.begin() + static_cast<std::ptrdiff_t>(p),
        points.begin() + static_cast<std::ptrdiff_t>(p + n));
    p += n;
  }
  std::vector<Path> out;
  out.reserve(parts.size());
  for (Parts& part : parts) {
    out.push_back(Path::FromParts(std::move(part.verbs), std::move(part.points),
                                  std::move(part.groups)));
  }
  return out;
}

}
