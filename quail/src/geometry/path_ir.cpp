/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/path_ir.h"

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <utility>

namespace quail::geometry {
namespace {

constexpr std::array<uint8_t, 4> kMagic = {'Q', 'P', 'I', 'R'};
constexpr std::array<uint32_t, 5> kVerbPoints = {1, 1, 2, 3, 0};

std::size_t Align4(std::size_t n) {
  return (n + 3U) & ~static_cast<std::size_t>(3U);
}

void Put16(std::vector<uint8_t>& b, std::size_t at, uint32_t v) {
  b[at] = static_cast<uint8_t>(v & 0xFFU);
  b[at + 1] = static_cast<uint8_t>((v >> 8U) & 0xFFU);
}

void Put32(std::vector<uint8_t>& b, std::size_t at, uint32_t v) {
  for (std::size_t i = 0; i < 4; ++i) {
    b[at + i] = static_cast<uint8_t>((v >> (8U * i)) & 0xFFU);
  }
}

uint32_t Get16(std::span<const uint8_t> b, std::size_t at) {
  return static_cast<uint32_t>(b[at]) |
         (static_cast<uint32_t>(b[at + 1]) << 8U);
}

uint32_t Get32(std::span<const uint8_t> b, std::size_t at) {
  uint32_t v = 0;
  for (std::size_t i = 0; i < 4; ++i) {
    v |= static_cast<uint32_t>(b[at + i]) << (8U * i);
  }
  return v;
}

struct Entry {
  uint32_t role, flags, subpaths, verbs, points, groups_at, verbs_at, points_at;
};

bool ReadEntry(std::span<const uint8_t> b, std::size_t at, Entry& e) {
  e = {
      .role = Get16(b, at),
      .flags = Get16(b, at + 2),
      .subpaths = Get32(b, at + 4),
      .verbs = Get32(b, at + 8),
      .points = Get32(b, at + 12),
      .groups_at = Get32(b, at + 16),
      .verbs_at = Get32(b, at + 20),
      .points_at = Get32(b, at + 24),
  };
  const auto fits = [&](uint64_t start, uint64_t length) {
    return start % 4 == 0 && start + length <= b.size();
  };
  return e.role <= static_cast<uint32_t>(LayerRole::kDecorationEdge) &&
         e.flags <= 3U && fits(e.groups_at, 2ULL * e.subpaths) &&
         fits(e.verbs_at, e.verbs) && fits(e.points_at, 8ULL * e.points);
}

bool ReadLayer(std::span<const uint8_t> b, const Entry& e, Layer& layer) {
  std::vector<uint8_t> verbs(e.verbs);
  for (std::size_t i = 0; i < verbs.size(); ++i) {
    verbs[i] = b[e.verbs_at + i];
  }
  uint64_t points = 0;
  uint64_t moves = 0;
  for (const uint8_t v : verbs) {
    if (v >= kVerbPoints.size()) {
      return false;
    }
    points += kVerbPoints.at(v);
    moves += v == 0 ? 1 : 0;
  }
  if (points != e.points || moves != e.subpaths ||
      (!verbs.empty() && verbs.front() != 0)) {
    return false;
  }
  std::vector<uint16_t> groups(e.subpaths);
  for (std::size_t i = 0; i < groups.size(); ++i) {
    groups[i] = static_cast<uint16_t>(Get16(b, e.groups_at + (2 * i)));
  }
  std::vector<int32_t> coords(2ULL * e.points);
  for (std::size_t i = 0; i < coords.size(); ++i) {
    coords[i] = static_cast<int32_t>(Get32(b, e.points_at + (4 * i)));
  }
  layer.role = static_cast<LayerRole>(e.role);
  layer.nonzero = (e.flags & 1U) != 0U;
  layer.palette = (e.flags & 2U) != 0U;
  layer.path =
      Path::FromParts(std::move(verbs), std::move(coords), std::move(groups));
  return true;
}

bool InBounds(const Path& path, const Geometry& g) {
  const auto& p = path.points();
  for (std::size_t i = 0; i + 1 < p.size(); i += 2) {
    if (p[i] < -g.width || p[i] > 2 * g.width || p[i + 1] < -g.height ||
        p[i + 1] > 2 * g.height) {
      return false;
    }
  }
  return true;
}

}

std::vector<uint8_t> SerializeIr(const Geometry& input) {
  Geometry geometry = input;
  if (!geometry.outline.empty()) {
    geometry.layers.push_back(
        {.role = LayerRole::kOutline, .path = input.outline});
  }
  std::size_t size =
      kIrHeaderSize + (kIrLayerEntrySize * geometry.layers.size());
  for (const Layer& l : geometry.layers) {
    size += Align4(2 * l.path.groups().size()) + Align4(l.path.verbs().size()) +
            (4 * l.path.points().size());
  }
  std::vector<uint8_t> b(size, 0);
  std::ranges::copy(kMagic, b.begin());
  Put16(b, 4, kIrFormatVersion);
  const bool placed = geometry.symbol_x >= 0 && geometry.symbol_y >= 0;
  Put16(b, 6, placed ? 3U : 1U);
  if (placed) {
    Put16(b, 28, static_cast<uint32_t>(geometry.symbol_x));
    Put16(b, 30, static_cast<uint32_t>(geometry.symbol_y));
  }
  Put32(b, 8, static_cast<uint32_t>(kUnit));
  Put32(b, 12, static_cast<uint32_t>(geometry.width));
  Put32(b, 16, static_cast<uint32_t>(geometry.height));
  Put32(b, 20, static_cast<uint32_t>(geometry.layers.size()));
  Put32(b, 24, static_cast<uint32_t>(size));
  std::size_t at = kIrHeaderSize + (kIrLayerEntrySize * geometry.layers.size());
  for (std::size_t i = 0; i < geometry.layers.size(); ++i) {
    const Path& p = geometry.layers[i].path;
    const std::size_t entry = kIrHeaderSize + (kIrLayerEntrySize * i);
    Put16(b, entry, static_cast<uint32_t>(geometry.layers[i].role));
    Put16(b, entry + 2,
          (geometry.layers[i].nonzero ? 1U : 0U) |
              (geometry.layers[i].palette ? 2U : 0U));
    Put32(b, entry + 4, static_cast<uint32_t>(p.groups().size()));
    Put32(b, entry + 8, static_cast<uint32_t>(p.verbs().size()));
    Put32(b, entry + 12, static_cast<uint32_t>(p.points().size() / 2));
    Put32(b, entry + 16, static_cast<uint32_t>(at));
    for (const uint16_t g : p.groups()) {
      Put16(b, at, g);
      at += 2;
    }
    at = Align4(at);
    Put32(b, entry + 20, static_cast<uint32_t>(at));
    std::copy(p.verbs().begin(), p.verbs().end(),
              b.begin() + static_cast<long>(at));
    at = Align4(at + p.verbs().size());
    Put32(b, entry + 24, static_cast<uint32_t>(at));
    for (const int32_t v : p.points()) {
      Put32(b, at, static_cast<uint32_t>(v));
      at += 4;
    }
  }
  return b;
}

bool ParseIr(std::span<const uint8_t> bytes, Geometry& out) {
  if (bytes.size() < kIrHeaderSize ||
      !std::equal(kMagic.begin(), kMagic.end(), bytes.begin()) ||
      Get16(bytes, 4) != kIrFormatVersion ||
      Get32(bytes, 8) != static_cast<uint32_t>(kUnit) ||
      Get32(bytes, 24) != bytes.size()) {
    return false;
  }
  const uint32_t count = Get32(bytes, 20);
  if (count > kLayerRoleCount + 2 ||
      kIrHeaderSize + (static_cast<uint64_t>(count) * kIrLayerEntrySize) >
          bytes.size()) {
    return false;
  }
  const bool placed = (Get16(bytes, 6) & 2U) != 0;
  Geometry g{
      .width = static_cast<int32_t>(Get32(bytes, 12)),
      .height = static_cast<int32_t>(Get32(bytes, 16)),
      .layers = {},
      .outline = {},
      .symbol_x = placed ? static_cast<int32_t>(Get16(bytes, 28)) : -1,
      .symbol_y = placed ? static_cast<int32_t>(Get16(bytes, 30)) : -1,
  };
  if (g.width <= 0 || g.height <= 0 || g.width > kIrMaxExtent ||
      g.height > kIrMaxExtent) {
    return false;
  }
  for (uint32_t i = 0; i < count; ++i) {
    Entry e{};
    Layer layer;
    if (!ReadEntry(bytes, kIrHeaderSize + (kIrLayerEntrySize * i), e) ||
        !ReadLayer(bytes, e, layer) || !InBounds(layer.path, g)) {
      return false;
    }
    if (layer.role == LayerRole::kOutline) {
      if (!g.outline.empty() || layer.path.empty()) {
        return false;
      }
      g.outline = std::move(layer.path);
      continue;
    }
    g.layers.push_back(std::move(layer));
  }
  out = std::move(g);
  return true;
}

}
