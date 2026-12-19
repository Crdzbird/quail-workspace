/* SPDX-License-Identifier: Apache-2.0 */
#include "raster/rasterizer.h"

#include <algorithm>
#include <array>
#include <bit>
#include <cstddef>
#include <cstdint>
#include <utility>
#include <vector>

#include "raster/edges.h"

namespace quail::raster {
namespace {

using geometry::kUnit;

/// One sub-row of samples, 64 per word, sample i at bit i % 64.
using Bits = std::vector<uint64_t>;

/// Sets samples [first, last) of `row`.
void Fill(Bits& row, int64_t first, int64_t last) {
  if (first >= last) {
    return;
  }
  const auto begin = static_cast<std::size_t>(first);
  const auto end = static_cast<std::size_t>(last - 1);
  const uint64_t head = ~uint64_t{0} << (begin % 64);
  const uint64_t tail = ~uint64_t{0} >> (63 - (end % 64));
  if (begin / 64 == end / 64) {
    row[begin / 64] |= head & tail;
    return;
  }
  row[begin / 64] |= head;
  for (std::size_t w = (begin / 64) + 1; w < end / 64; ++w) {
    row[w] = ~uint64_t{0};
  }
  row[end / 64] |= tail;
}

/// Turns the toggles in `row` into the samples between them: sample i is
/// covered when an odd number of toggles lie at or before it.
void FillBetween(Bits& row) {
  uint64_t carry = 0;
  for (uint64_t& w : row) {
    for (const unsigned n : {1U, 2U, 4U, 8U, 16U, 32U}) {
      w ^= w << n;
    }
    w ^= carry;
    carry = uint64_t{0} - (w >> 63U);
  }
}

/// Walks down the sub-rows of one path and keeps the samples its fill
/// covers on the current one.
class Scan {
 public:
  Scan(const geometry::Path& path, int64_t scale, const Grid& grid,
       bool nonzero)
      : outline_(OutlineOf(path, scale, grid)),
        columns_(grid.columns),
        bits_((static_cast<std::size_t>(grid.columns) + 63) / 64, 0),
        turns_(nonzero ? static_cast<std::size_t>(grid.columns) : 0, 0) {}

  [[nodiscard]] const Bits& bits() const { return bits_; }

  /// Moves to sub-row `y`, the one after the last call's. Returns whether
  /// the covered samples may have changed.
  bool Advance(int32_t y) {
    const bool edges_changed = MoveEdges(y);
    const auto crossings = outline_.crossings[y];
    const bool changed = edges_changed || moving_ || !crossings.empty();
    if (!changed && !crossed_) {
      return false;
    }
    crossed_ = !crossings.empty();
    std::ranges::fill(bits_, 0);
    for (const Crossing& c : crossings) {
      Cross(c);
    }
    for (const Edge& e : active_) {
      Cross({.sample = SampleAt(e.x, columns_), .winding = e.winding});
    }
    if (turns_.empty()) {
      FillBetween(bits_);
      return true;
    }
    FillWinding();
    return true;
  }

 private:
  /// Steps the edges that go on, drops the others and takes in new ones.
  /// Returns whether the set changed.
  bool MoveEdges(int32_t y) {
    const auto before = active_.size();
    std::erase_if(active_, [y](const Edge& e) { return e.end <= y; });
    const bool left = active_.size() != before;
    moving_ = false;
    for (Edge& e : active_) {
      Step(e);
      moving_ = moving_ || e.side != 0;
    }
    const auto entering = outline_.edges[y];
    active_.insert(active_.end(), entering.begin(), entering.end());
    return left || !entering.empty();
  }

  /// Notes a crossing: a toggle for even-odd fills; for non-zero fills the
  /// sample is marked and its turns added up.
  void Cross(const Crossing& c) {
    if (c.sample >= columns_) {
      return;
    }
    const auto i = static_cast<std::size_t>(c.sample);
    const uint64_t bit = uint64_t{1} << (i % 64);
    if (turns_.empty()) {
      bits_[i / 64] ^= bit;
      return;
    }
    bits_[i / 64] |= bit;
    turns_[i] += c.winding;
  }

  /// Covers the samples with a winding number other than zero. The marked
  /// samples are visited in order, so no crossing needs sorting.
  void FillWinding() {
    int32_t winding = 0;
    int64_t start = 0;
    for (std::size_t w = 0; w < bits_.size(); ++w) {
      uint64_t marks = std::exchange(bits_[w], 0);
      for (; marks != 0; marks &= marks - 1) {
        const std::size_t i =
            (w * 64) + static_cast<std::size_t>(std::countr_zero(marks));
        const int32_t before = winding;
        winding += std::exchange(turns_[i], 0);
        if (before == 0) {
          start = static_cast<int64_t>(i);
        }
        if (before != 0 && winding == 0) {
          spans_.emplace_back(start, i);
        }
      }
    }
    if (winding != 0) {
      spans_.emplace_back(start, columns_);
    }
    for (const auto& [first, last] : spans_) {
      Fill(bits_, first, last);
    }
    spans_.clear();
  }

  Outline outline_;
  int32_t columns_;
  Bits bits_;
  /// Turns per sample on the current row; empty for even-odd fills.
  std::vector<int32_t> turns_;
  std::vector<Edge> active_;
  std::vector<std::pair<int64_t, int64_t>> spans_;
  bool moving_ = false;
  bool crossed_ = false;
};

/// A layer, and whether it is drawn only inside the outline (ADR 0024).
struct LayerScan {
  Scan scan;
  bool clipped = false;
};

/// Counts the covered samples of eight pixels at a time.
class PixelRow {
 public:
  explicit PixelRow(std::size_t words) : even_(words, 0), odd_(words, 0) {}

  void Clear() {
    std::ranges::fill(even_, 0);
    std::ranges::fill(odd_, 0);
  }

  /// Adds the samples of one sub-row: four per pixel, so each half byte of
  /// a word belongs to one pixel.
  void Add(const Bits& cover) {
    constexpr uint64_t kPairs = 0x5555555555555555ULL;
    constexpr uint64_t kNibbles = 0x3333333333333333ULL;
    constexpr uint64_t kBytes = 0x0F0F0F0F0F0F0F0FULL;
    for (std::size_t w = 0; w < cover.size(); ++w) {
      const uint64_t pairs = cover[w] - ((cover[w] >> 1U) & kPairs);
      const uint64_t counts = (pairs & kNibbles) + ((pairs >> 2U) & kNibbles);
      even_[w] += counts & kBytes;
      odd_[w] += (counts >> 4U) & kBytes;
    }
  }

  void Write(uint8_t* out, std::size_t width) const {
    constexpr std::size_t kSamples = std::size_t{kSub} * kSub;
    constexpr auto kGray = [] {
      std::array<uint8_t, kSamples + 1> gray{};
      for (std::size_t n = 0; n < gray.size(); ++n) {
        gray.at(n) = static_cast<uint8_t>(255 - ((n * 255) / kSamples));
      }
      return gray;
    }();
    for (std::size_t x = 0; x < width; ++x) {
      const uint64_t counts = x % 2 == 0 ? even_[x / 16] : odd_[x / 16];
      out[x] = kGray[(counts >> (8 * ((x % 16) / 2))) & 0xFFU];
    }
  }

 private:
  std::vector<uint64_t> even_;
  std::vector<uint64_t> odd_;
};

/// Draws the union of every layer row by row.
class Painter {
 public:
  Painter(const geometry::Geometry& geometry, int32_t ppm, Raster& out)
      : out_(&out),
        words_(
            ((static_cast<std::size_t>(out.width) * std::size_t{kSub}) + 63) /
            64),
        outline_(MakeScan(geometry.outline, ppm, false)),
        cover_(words_, 0),
        pixels_(words_) {
    layers_.reserve(geometry.layers.size());
    for (const auto& layer : geometry.layers) {
      layers_.push_back({
          .scan = MakeScan(layer.path, ppm, layer.nonzero),
          .clipped = layer.role == geometry::LayerRole::kDecorationEdge &&
                     !geometry.outline.empty(),
      });
    }
  }

  void Paint() {
    const auto width = static_cast<std::size_t>(out_->width);
    bool uniform = false;
    for (int32_t y = 0; y < out_->height; ++y) {
      uint8_t* row = out_->gray.data() + (static_cast<std::size_t>(y) * width);
      const int32_t first = y * kSub;
      const bool same = !AddRow(first) && uniform;
      uniform = true;
      for (int32_t s = 1; s < kSub; ++s) {
        uniform = !AddRow(first + s) && uniform;
      }
      if (same && uniform) {
        std::copy_n(row - width, width, row);
        pixels_.Clear();
        continue;
      }
      pixels_.Write(row, width);
      pixels_.Clear();
    }
  }

 private:
  [[nodiscard]] Scan MakeScan(const geometry::Path& path, int32_t ppm,
                              bool nonzero) const {
    return {path,
            int64_t{2} * kSub * ppm,
            {.rows = out_->height * kSub, .columns = out_->width * kSub},
            nonzero};
  }

  /// Adds sub-row `y` to the pixel counts. Returns whether its samples may
  /// differ from the last sub-row's.
  bool AddRow(int32_t y) {
    bool changed = outline_.Advance(y);
    for (LayerScan& layer : layers_) {
      changed = layer.scan.Advance(y) || changed;
    }
    if (changed) {
      std::ranges::fill(cover_, 0);
      for (const LayerScan& layer : layers_) {
        const Bits& bits = layer.scan.bits();
        for (std::size_t w = 0; w < words_; ++w) {
          cover_[w] |= layer.clipped ? bits[w] & outline_.bits()[w] : bits[w];
        }
      }
    }
    pixels_.Add(cover_);
    return changed;
  }

  Raster* out_;
  std::size_t words_;
  Scan outline_;
  std::vector<LayerScan> layers_;
  Bits cover_;
  PixelRow pixels_;
};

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
  Raster out{
      .width = (geometry.width / kUnit) * pixels_per_module,
      .height = (geometry.height / kUnit) * pixels_per_module,
      .gray = {},
  };
  out.gray.resize(static_cast<std::size_t>(out.width) *
                  static_cast<std::size_t>(out.height));
  Painter(geometry, pixels_per_module, out).Paint();
  return out;
}

}
