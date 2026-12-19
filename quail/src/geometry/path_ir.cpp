/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/path_ir.h"

#include <array>
#include <bit>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <utility>

namespace quail::geometry {
namespace {

/// "QPIR", little-endian.
constexpr uint32_t kMagic = 0x52495051U;
constexpr std::array<uint32_t, 5> kVerbPoints = {1, 1, 2, 3, 0};

std::size_t Align4(std::size_t n) {
  return (n + 3U) & ~static_cast<std::size_t>(3U);
}

/// Arrays are copied as they lie in memory, and the IR is little-endian.
static_assert(std::endian::native == std::endian::little);

/// Writes little-endian values.
class Writer {
 public:
  explicit Writer(std::size_t size) : bytes_(size, 0) {}

  void Put16(std::size_t at, uint32_t v) {
    bytes_[at] = static_cast<uint8_t>(v & 0xFFU);
    bytes_[at + 1] = static_cast<uint8_t>((v >> 8U) & 0xFFU);
  }

  void Put32(std::size_t at, uint32_t v) {
    Put16(at, v & 0xFFFFU);
    Put16(at + 2, v >> 16U);
  }

  template <typename T>
  void Copy(std::size_t at, const std::vector<T>& values) {
    if (!values.empty()) {
      std::memcpy(&bytes_[at], values.data(), values.size() * sizeof(T));
    }
  }

  std::vector<uint8_t> Release() && { return std::move(bytes_); }

 private:
  std::vector<uint8_t> bytes_;
};

uint32_t Get16(std::span<const uint8_t> b, std::size_t at) {
  return static_cast<uint32_t>(b[at]) |
         (static_cast<uint32_t>(b[at + 1]) << 8U);
}

uint32_t Get32(std::span<const uint8_t> b, std::size_t at) {
  return Get16(b, at) | (Get16(b, at + 2) << 16U);
}

/// The `count` values at `at`, which must lie inside `b`.
template <typename T>
std::vector<T> Copy(std::span<const uint8_t> b, std::size_t at,
                    std::size_t count) {
  std::vector<T> out(count);
  if (count > 0) {
    std::memcpy(out.data(), &b[at], count * sizeof(T));
  }
  return out;
}

/// A path to write, with its layer's role and flags.
struct PathEntry {
  LayerRole role;
  uint32_t flags;
  const Path* path;
};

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
  auto verbs = Copy<uint8_t>(b, e.verbs_at, e.verbs);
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
  layer.role = static_cast<LayerRole>(e.role);
  layer.nonzero = (e.flags & 1U) != 0U;
  layer.palette = (e.flags & 2U) != 0U;
  layer.path =
      Path::FromParts(std::move(verbs),
                      Copy<int32_t>(b, e.points_at, std::size_t{2} * e.points),
                      Copy<uint16_t>(b, e.groups_at, e.subpaths));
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

std::vector<uint8_t> SerializeIr(const Geometry& geometry) {
  std::vector<PathEntry> entries;
  for (const Layer& l : geometry.layers) {
    const uint32_t flags = (l.nonzero ? 1U : 0U) | (l.palette ? 2U : 0U);
    entries.push_back({.role = l.role, .flags = flags, .path = &l.path});
  }
  if (!geometry.outline.empty()) {
    entries.push_back(
        {.role = LayerRole::kOutline, .flags = 0, .path = &geometry.outline});
  }
  std::size_t at = kIrHeaderSize + (kIrLayerEntrySize * entries.size());
  std::size_t size = at;
  for (const PathEntry& e : entries) {
    size += Align4(2 * e.path->groups().size()) +
            Align4(e.path->verbs().size()) + (4 * e.path->points().size());
  }
  Writer w(size);
  w.Put32(0, kMagic);
  w.Put16(4, kIrFormatVersion);
  const bool placed = geometry.symbol_x >= 0 && geometry.symbol_y >= 0;
  w.Put16(6, placed ? 3U : 1U);
  if (placed) {
    w.Put16(28, static_cast<uint32_t>(geometry.symbol_x));
    w.Put16(30, static_cast<uint32_t>(geometry.symbol_y));
  }
  w.Put32(8, static_cast<uint32_t>(kUnit));
  w.Put32(12, static_cast<uint32_t>(geometry.width));
  w.Put32(16, static_cast<uint32_t>(geometry.height));
  w.Put32(20, static_cast<uint32_t>(entries.size()));
  w.Put32(24, static_cast<uint32_t>(size));
  std::size_t entry = kIrHeaderSize;
  for (const PathEntry& e : entries) {
    const Path& p = *e.path;
    w.Put16(entry, static_cast<uint32_t>(e.role));
    w.Put16(entry + 2, e.flags);
    w.Put32(entry + 4, static_cast<uint32_t>(p.groups().size()));
    w.Put32(entry + 8, static_cast<uint32_t>(p.verbs().size()));
    w.Put32(entry + 12, static_cast<uint32_t>(p.points().size() / 2));
    w.Put32(entry + 16, static_cast<uint32_t>(at));
    w.Copy(at, p.groups());
    at += Align4(2 * p.groups().size());
    w.Put32(entry + 20, static_cast<uint32_t>(at));
    w.Copy(at, p.verbs());
    at += Align4(p.verbs().size());
    w.Put32(entry + 24, static_cast<uint32_t>(at));
    w.Copy(at, p.points());
    at += 4 * p.points().size();
    entry += kIrLayerEntrySize;
  }
  return std::move(w).Release();
}

bool ParseIr(std::span<const uint8_t> bytes, Geometry& out) {
  if (bytes.size() < kIrHeaderSize || Get32(bytes, 0) != kMagic ||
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
