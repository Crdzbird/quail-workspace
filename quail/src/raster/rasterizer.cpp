/* SPDX-License-Identifier: Apache-2.0 */
#include "raster/rasterizer.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <utility>

namespace quail::raster {
namespace {

using geometry::kUnit;
using geometry::Path;
using geometry::Verb;

constexpr int64_t kSub = 4;
constexpr int64_t kSteps = 16;

struct Edge {
  int64_t x0, y0, x1, y1;
};

void AddEdge(std::vector<Edge>& edges, int64_t x0, int64_t y0, int64_t x1,
             int64_t y1) {
  if (y0 != y1) {
    edges.push_back({.x0 = x0, .y0 = y0, .x1 = x1, .y1 = y1});
  }
}

std::vector<Edge> Flatten(const Path& path, int64_t scale) {
  std::vector<Edge> edges;
  const auto& pts = path.points();
  std::size_t p = 0;
  int64_t cx = 0;
  int64_t cy = 0;
  int64_t sx = 0;
  int64_t sy = 0;
  const auto pt = [&](std::size_t i) { return pts[i] * scale; };
  for (const uint8_t v : path.verbs()) {
    switch (static_cast<Verb>(v)) {
      case Verb::kMove:
        AddEdge(edges, cx, cy, sx, sy);
        cx = sx = pt(p);
        cy = sy = pt(p + 1);
        p += 2;
        break;
      case Verb::kLine:
        AddEdge(edges, cx, cy, pt(p), pt(p + 1));
        cx = pt(p);
        cy = pt(p + 1);
        p += 2;
        break;
      case Verb::kQuad:
      case Verb::kCubic: {
        const bool cubic = static_cast<Verb>(v) == Verb::kCubic;
        const int64_t x1 = pt(p);
        const int64_t y1 = pt(p + 1);
        const int64_t x2 = cubic ? pt(p + 2) : x1;
        const int64_t y2 = cubic ? pt(p + 3) : y1;
        const int64_t x3 = cubic ? pt(p + 4) : pt(p + 2);
        const int64_t y3 = cubic ? pt(p + 5) : pt(p + 3);
        int64_t px = cx;
        int64_t py = cy;
        for (int64_t i = 1; i <= kSteps; ++i) {
          const int64_t a = kSteps - i;
          const int64_t d = kSteps * kSteps * kSteps;
          const int64_t nx = ((a * a * a * cx) + (3 * a * a * i * x1) +
                              (3 * a * i * i * x2) + (i * i * i * x3)) /
                             d;
          const int64_t ny = ((a * a * a * cy) + (3 * a * a * i * y1) +
                              (3 * a * i * i * y2) + (i * i * i * y3)) /
                             d;
          AddEdge(edges, px, py, nx, ny);
          px = nx;
          py = ny;
        }
        cx = x3;
        cy = y3;
        p += cubic ? 6 : 4;
        break;
      }
      case Verb::kClose:
        AddEdge(edges, cx, cy, sx, sy);
        cx = sx;
        cy = sy;
        break;
    }
  }
  AddEdge(edges, cx, cy, sx, sy);
  return edges;
}

void MarkSpans(std::vector<int64_t>& xs, std::vector<uint8_t>& row,
               int64_t step) {
  std::ranges::sort(xs);
  const auto columns = static_cast<int64_t>(row.size());
  for (std::size_t i = 0; i + 1 < xs.size(); i += 2) {
    const int64_t first =
        std::max<int64_t>(0, (xs[i] - (step / 2) + step - 1) / step);
    const int64_t last =
        std::min<int64_t>(columns, (xs[i + 1] - (step / 2) + step - 1) / step);
    for (int64_t s = first; s < last; ++s) {
      row[static_cast<std::size_t>(s)] = 1;
    }
  }
}

/// Marks the spans of non-zero winding. Each entry of `xs` is twice the
/// crossing x plus 1 for an edge going down, 0 for one going up.
void MarkWinding(std::vector<int64_t>& xs, std::vector<uint8_t>& row,
                 int64_t step) {
  std::ranges::sort(xs);
  int64_t winding = 0;
  int64_t start = 0;
  for (const int64_t v : xs) {
    const int64_t down = ((v % 2) + 2) % 2;
    const int64_t x = (v - down) / 2;
    const int64_t before = winding;
    winding += down != 0 ? 1 : -1;
    if (before == 0) {
      start = x;
    }
    if (winding == 0) {
      std::vector<int64_t> span = {start, x};
      MarkSpans(span, row, step);
    }
  }
}

struct Scan {
  std::vector<Edge> edges;
  std::size_t next = 0;
  std::vector<Edge> active;
  /// Drawn only inside the outline (the decoration edge, ADR 0024).
  bool clipped = false;
  /// Filled with the non-zero winding rule (ADR 0025).
  bool nonzero = false;
};

Scan PrepareScan(const Path& path, int64_t scale, bool clipped, bool nonzero) {
  Scan scan{
      .edges = Flatten(path, scale),
      .next = 0,
      .active = {},
      .clipped = clipped,
      .nonzero = nonzero,
  };
  std::ranges::sort(scan.edges, [](const Edge& a, const Edge& b) {
    return std::min(a.y0, a.y1) < std::min(b.y0, b.y1);
  });
  return scan;
}

std::vector<Scan> PrepareLayers(const geometry::Geometry& geometry,
                                int64_t scale) {
  std::vector<Scan> layers;
  layers.reserve(geometry.layers.size());
  for (const auto& layer : geometry.layers) {
    layers.push_back(
        PrepareScan(layer.path, scale,
                    layer.role == geometry::LayerRole::kDecorationEdge &&
                        !geometry.outline.empty(),
                    layer.nonzero));
  }
  return layers;
}

/// Marks the spans of `scan` on sub-row `y` in `row`, keeping what is
/// already marked.
void ScanRow(Scan& scan, int64_t y, int64_t step, std::vector<int64_t>& xs,
             std::vector<uint8_t>& row) {
  while (scan.next < scan.edges.size() &&
         std::min(scan.edges[scan.next].y0, scan.edges[scan.next].y1) <= y) {
    scan.active.push_back(scan.edges[scan.next]);
    ++scan.next;
  }
  std::erase_if(scan.active,
                [y](const Edge& e) { return std::max(e.y0, e.y1) <= y; });
  xs.clear();
  for (const Edge& e : scan.active) {
    if ((e.y0 <= y && y < e.y1) || (e.y1 <= y && y < e.y0)) {
      const int64_t x = e.x0 + (((y - e.y0) * (e.x1 - e.x0)) / (e.y1 - e.y0));
      xs.push_back(scan.nonzero ? (x * 2) + (e.y1 > e.y0 ? 1 : 0) : x);
    }
  }
  if (scan.nonzero) {
    MarkWinding(xs, row, step);
    return;
  }
  MarkSpans(xs, row, step);
}

/// Rows of sub-samples reused for every sub-row.
struct Rows {
  std::vector<uint8_t> cover;
  std::vector<uint8_t> clip;
  std::vector<uint8_t> part;
  std::vector<int64_t> xs;
};

void CoverRow(std::vector<Scan>& layers, Scan& outline, int64_t y, int64_t step,
              Rows& r) {
  std::ranges::fill(r.cover, 0);
  std::ranges::fill(r.clip, 0);
  ScanRow(outline, y, step, r.xs, r.clip);
  for (Scan& scan : layers) {
    if (!scan.clipped) {
      ScanRow(scan, y, step, r.xs, r.cover);
      continue;
    }
    std::ranges::fill(r.part, 0);
    ScanRow(scan, y, step, r.xs, r.part);
    for (std::size_t i = 0; i < r.cover.size(); ++i) {
      r.cover[i] = (r.cover[i] != 0 || (r.part[i] != 0 && r.clip[i] != 0))
                       ? uint8_t{1}
                       : uint8_t{0};
    }
  }
}

bool ValidInput(const geometry::Geometry& g, int32_t ppm) {
  constexpr int32_t kMaxExtent = 16384 * kUnit;
  if (ppm < 1 || ppm > kMaxPixelsPerModule || g.width <= 0 || g.height <= 0 ||
      g.width % kUnit != 0 || g.height % kUnit != 0 || g.width > kMaxExtent ||
      g.height > kMaxExtent) {
    return false;
  }
  const int64_t w = static_cast<int64_t>(g.width / kUnit) * ppm;
  const int64_t h = static_cast<int64_t>(g.height / kUnit) * ppm;
  return w * h <= kMaxPixels;
}

}

Raster Rasterize(const geometry::Geometry& geometry,
                 int32_t pixels_per_module) {
  if (!ValidInput(geometry, pixels_per_module)) {
    return {};
  }
  const int64_t ppm = pixels_per_module;
  const int64_t step = int64_t{2} * kUnit;
  Raster out{
      .width = static_cast<int32_t>((geometry.width / kUnit) * ppm),
      .height = static_cast<int32_t>((geometry.height / kUnit) * ppm),
      .gray = {},
  };
  out.gray.assign(static_cast<std::size_t>(out.width) *
                      static_cast<std::size_t>(out.height),
                  255);
  std::vector<Scan> layers = PrepareLayers(geometry, 2 * kSub * ppm);
  Scan outline = PrepareScan(geometry.outline, 2 * kSub * ppm, false, false);
  const auto sub_columns = static_cast<std::size_t>(out.width) * kSub;
  Rows r{
      .cover = std::vector<uint8_t>(sub_columns),
      .clip = std::vector<uint8_t>(sub_columns),
      .part = std::vector<uint8_t>(sub_columns),
      .xs = {},
  };
  std::vector<int32_t> counts(static_cast<std::size_t>(out.width));
  for (int32_t py = 0; py < out.height; ++py) {
    std::ranges::fill(counts, 0);
    for (int64_t sy = 0; sy < kSub; ++sy) {
      CoverRow(layers, outline, ((2 * ((kSub * py) + sy)) + 1) * kUnit, step,
               r);
      for (std::size_t s = 0; s < sub_columns; ++s) {
        counts[s / kSub] += r.cover[s];
      }
    }
    for (int32_t px = 0; px < out.width; ++px) {
      const auto i =
          (static_cast<std::size_t>(py) * static_cast<std::size_t>(out.width)) +
          static_cast<std::size_t>(px);
      out.gray[i] = static_cast<uint8_t>(
          255 -
          ((static_cast<int64_t>(counts[static_cast<std::size_t>(px)]) * 255) /
           (kSub * kSub)));
    }
  }
  return out;
}

}
