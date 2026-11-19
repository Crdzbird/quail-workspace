/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/contours.h"

#include <array>
#include <cstddef>
#include <cstdint>

namespace quail::geometry {
namespace {

constexpr std::array<int, 4> kDx = {1, 0, -1, 0};
constexpr std::array<int, 4> kDy = {0, 1, 0, -1};

class EdgeGrid {
 public:
  EdgeGrid(int width, int height)
      : stride_(width + 1),
        out_(static_cast<std::size_t>((width + 1) * (height + 1)), 0) {}

  void Add(int x, int y, int dir) { out_[Index(x, y)] |= Bit(dir); }
  [[nodiscard]] bool Has(int x, int y, int dir) const {
    return (out_[Index(x, y)] & Bit(dir)) != 0;
  }
  void Remove(int x, int y, int dir) {
    out_[Index(x, y)] &= static_cast<uint8_t>(~Bit(dir));
  }
  [[nodiscard]] int stride() const { return stride_; }
  [[nodiscard]] std::size_t cells() const { return out_.size(); }

 private:
  static uint8_t Bit(int dir) {
    return static_cast<uint8_t>(1U << static_cast<unsigned>(dir));
  }
  [[nodiscard]] std::size_t Index(int x, int y) const {
    return (static_cast<std::size_t>(y) * static_cast<std::size_t>(stride_)) +
           static_cast<std::size_t>(x);
  }

  int stride_;
  std::vector<uint8_t> out_;
};

bool Dark(const std::vector<uint8_t>& mask, int width, int height, int x,
          int y) {
  return x >= 0 && y >= 0 && x < width && y < height &&
         mask[(static_cast<std::size_t>(y) * static_cast<std::size_t>(width)) +
              static_cast<std::size_t>(x)] != 0;
}

EdgeGrid BuildEdges(const std::vector<uint8_t>& mask, int width, int height) {
  EdgeGrid edges(width, height);
  for (int y = 0; y < height; ++y) {
    for (int x = 0; x < width; ++x) {
      if (!Dark(mask, width, height, x, y)) {
        continue;
      }
      if (!Dark(mask, width, height, x, y - 1)) {
        edges.Add(x, y, 0);
      }
      if (!Dark(mask, width, height, x + 1, y)) {
        edges.Add(x + 1, y, 1);
      }
      if (!Dark(mask, width, height, x, y + 1)) {
        edges.Add(x + 1, y + 1, 2);
      }
      if (!Dark(mask, width, height, x - 1, y)) {
        edges.Add(x, y + 1, 3);
      }
    }
  }
  return edges;
}

std::vector<GridPoint> FollowLoop(EdgeGrid& edges, int sx, int sy, int sdir) {
  std::vector<GridPoint> corners;
  int x = sx;
  int y = sy;
  int dir = sdir;
  while (true) {
    edges.Remove(x, y, dir);
    x += kDx.at(static_cast<std::size_t>(dir));
    y += kDy.at(static_cast<std::size_t>(dir));
    int next = -1;
    for (const int turn : {1, 0, 3}) {
      const int candidate = (dir + turn) % 4;
      if (edges.Has(x, y, candidate) ||
          (x == sx && y == sy && candidate == sdir)) {
        next = candidate;
        break;
      }
    }
    if (next < 0) {
      return corners;
    }
    if (next != dir) {
      corners.push_back({.x = x, .y = y});
    }
    if (x == sx && y == sy && next == sdir) {
      return corners;
    }
    dir = next;
  }
}

}

std::vector<std::vector<GridPoint>> TraceLoops(const std::vector<uint8_t>& mask,
                                               int width, int height) {
  EdgeGrid edges = BuildEdges(mask, width, height);
  std::vector<std::vector<GridPoint>> loops;
  for (int y = 0; y <= height; ++y) {
    for (int x = 0; x <= width; ++x) {
      for (int dir = 0; dir < 4; ++dir) {
        if (edges.Has(x, y, dir)) {
          loops.push_back(FollowLoop(edges, x, y, dir));
        }
      }
    }
  }
  return loops;
}

void AddRoundedLoop(Path& path, const std::vector<GridPoint>& loop, int32_t ox,
                    int32_t oy, int32_t convex, int32_t concave,
                    uint16_t group) {
  const std::size_t n = loop.size();
  if (n < 3) {
    return;
  }
  const auto sign = [](int32_t v) { return (v > 0) - (v < 0); };
  const auto at = [&](std::size_t i) { return loop[i % n]; };
  struct Corner {
    int32_t x, y, inx, iny, outx, outy, r;
  };
  std::vector<Corner> corners;
  corners.reserve(n);
  for (std::size_t i = 0; i < n; ++i) {
    const GridPoint prev = at(i + n - 1);
    const GridPoint cur = at(i);
    const GridPoint next = at(i + 1);
    const int32_t inx = sign(cur.x - prev.x);
    const int32_t iny = sign(cur.y - prev.y);
    const int32_t outx = sign(next.x - cur.x);
    const int32_t outy = sign(next.y - cur.y);
    const bool is_convex = (inx * outy) - (iny * outx) > 0;
    corners.push_back({
        .x = ox + (cur.x * kUnit),
        .y = oy + (cur.y * kUnit),
        .inx = inx,
        .iny = iny,
        .outx = outx,
        .outy = outy,
        .r = is_convex ? convex : concave,
    });
  }
  const Corner& first = corners.front();
  path.MoveTo(first.x + (first.r * first.outx),
              first.y + (first.r * first.outy), group);
  for (std::size_t j = 1; j <= n; ++j) {
    const Corner& c = corners[j % n];
    if (c.r == 0) {
      if (j < n) {
        path.LineTo(c.x, c.y);
      }
      continue;
    }
    const int32_t inner = c.r - Kappa(c.r);
    path.LineTo(c.x - (c.r * c.inx), c.y - (c.r * c.iny));
    path.CubicTo(c.x - (inner * c.inx), c.y - (inner * c.iny),
                 c.x + (inner * c.outx), c.y + (inner * c.outy),
                 c.x + (c.r * c.outx), c.y + (c.r * c.outy));
  }
  path.Close();
}

}
