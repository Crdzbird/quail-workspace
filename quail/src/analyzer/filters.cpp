/* SPDX-License-Identifier: Apache-2.0 */
#include "analyzer/filters.h"

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <vector>

#include "analyzer/analyzer.h"

namespace quail::analyzer {
namespace {

using raster::Raster;

constexpr std::size_t kRadius = kAnalysisPixels / 4;
constexpr std::size_t kTaps = (2 * kRadius) + 1;
constexpr int32_t kBlock = 2 * kAnalysisPixels;

/// The rounded mean of `kTaps` pixels, given their sum.
uint8_t Mean(unsigned sum) {
  return static_cast<uint8_t>((sum + (kTaps / 2)) / kTaps);
}

std::size_t Width(const Raster& r) { return static_cast<std::size_t>(r.width); }

std::span<const uint8_t> Row(const Raster& r, int32_t y) {
  return std::span(r.gray).subspan(static_cast<std::size_t>(y) * Width(r),
                                   Width(r));
}

std::span<uint8_t> Row(Raster& r, int32_t y) {
  return std::span(r.gray).subspan(static_cast<std::size_t>(y) * Width(r),
                                   Width(r));
}

Raster SameSize(const Raster& in) {
  return {
      .width = in.width,
      .height = in.height,
      .gray = std::vector<uint8_t>(in.gray.size()),
  };
}

Raster BlurRows(const Raster& in) {
  Raster out = SameSize(in);
  std::vector<uint8_t> padded(Width(in) + (2 * kRadius), 255);
  for (int32_t y = 0; y < in.height; ++y) {
    std::ranges::copy(Row(in, y), padded.begin() + kRadius);
    const uint8_t* p = padded.data();
    const std::span<uint8_t> to = Row(out, y);
    for (std::size_t x = 0; x < to.size(); ++x) {
      to[x] = Mean(unsigned{p[x]} + p[x + 1] + p[x + 2] + p[x + 3] + p[x + 4]);
    }
  }
  return out;
}

Raster BlurColumns(const Raster& in) {
  Raster out = SameSize(in);
  const std::vector<uint8_t> light(Width(in), 255);
  for (int32_t y = 0; y < in.height; ++y) {
    std::array<const uint8_t*, kTaps> rows{};
    for (std::size_t i = 0; i < kTaps; ++i) {
      const int32_t at = y + static_cast<int32_t>(i) - int32_t{kRadius};
      const bool inside = at >= 0 && at < in.height;
      rows.at(i) = inside ? Row(in, at).data() : light.data();
    }
    const std::span<uint8_t> to = Row(out, y);
    for (std::size_t x = 0; x < to.size(); ++x) {
      to[x] = Mean(unsigned{rows[0][x]} + rows[1][x] + rows[2][x] + rows[3][x] +
                   rows[4][x]);
    }
  }
  return out;
}

/// Sums and pixel counts of the blocks, `columns` per row of blocks.
struct Blocks {
  int32_t columns = 0;
  int32_t rows = 0;
  std::vector<int64_t> sums;
  std::vector<int64_t> counts;
};

Blocks SumBlocks(const Raster& in) {
  Blocks b{
      .columns = (in.width + kBlock - 1) / kBlock,
      .rows = (in.height + kBlock - 1) / kBlock,
      .sums = {},
      .counts = {},
  };
  const auto columns = static_cast<std::size_t>(b.columns);
  b.sums.assign(columns * static_cast<std::size_t>(b.rows), 0);
  b.counts.assign(b.sums.size(), 0);
  for (int32_t y = 0; y < in.height; ++y) {
    std::span<const uint8_t> left = Row(in, y);
    const std::size_t row = static_cast<std::size_t>(y / kBlock) * columns;
    for (std::size_t c = 0; c < columns; ++c) {
      const std::size_t n = std::min<std::size_t>(left.size(), kBlock);
      unsigned sum = 0;
      for (const uint8_t gray : left.first(n)) {
        sum += gray;
      }
      b.sums[row + c] += sum;
      b.counts[row + c] += static_cast<int64_t>(n);
      left = left.subspan(n);
    }
  }
  return b;
}

/// The mean of the 5 x 5 blocks around block (bx, by).
int32_t MeanAround(const Blocks& b, int32_t bx, int32_t by) {
  int64_t sum = 0;
  int64_t count = 0;
  for (int32_t y = std::max(0, by - 2); y <= std::min(b.rows - 1, by + 2);
       ++y) {
    for (int32_t x = std::max(0, bx - 2); x <= std::min(b.columns - 1, bx + 2);
         ++x) {
      const std::size_t i =
          (static_cast<std::size_t>(y) * static_cast<std::size_t>(b.columns)) +
          static_cast<std::size_t>(x);
      sum += b.sums[i];
      count += b.counts[i];
    }
  }
  return static_cast<int32_t>(sum / count);
}

}

Raster Blur(const Raster& in) { return BlurColumns(BlurRows(in)); }

Raster Binarize(const Raster& in) {
  const Blocks blocks = SumBlocks(in);
  Raster out = SameSize(in);
  std::vector<uint8_t> threshold(static_cast<std::size_t>(blocks.columns) *
                                 kBlock);
  for (int32_t y = 0; y < in.height; ++y) {
    if (y % kBlock == 0) {
      for (int32_t x = 0; x < blocks.columns; ++x) {
        std::fill_n(threshold.begin() + (static_cast<long>(x) * kBlock), kBlock,
                    static_cast<uint8_t>(MeanAround(blocks, x, y / kBlock)));
      }
    }
    const std::span<const uint8_t> from = Row(in, y);
    const std::span<uint8_t> to = Row(out, y);
    for (std::size_t x = 0; x < to.size(); ++x) {
      to[x] = from[x] < threshold[x] ? 0 : 255;
    }
  }
  return out;
}

}
