/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/components.h"

#include <algorithm>
#include <bit>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <span>
#include <vector>

namespace quail::reader {
namespace {

/// Dark pixels [from, to) of row `y`. `parent` links runs that touch; it is
/// never larger than the run's own index.
struct Run {
  int32_t y = 0;
  int32_t from = 0;
  int32_t to = 0;
  uint32_t parent = 0;
};

uint32_t Root(std::vector<Run>& runs, uint32_t i) {
  while (runs[i].parent != i) {
    runs[i].parent = runs[runs[i].parent].parent;
    i = runs[i].parent;
  }
  return i;
}

/// Joins two runs; the earlier root stays, so a component is known by its
/// first run in reading order.
void Join(std::vector<Run>& runs, uint32_t a, uint32_t b) {
  const uint32_t ra = Root(runs, a);
  const uint32_t rb = Root(runs, b);
  runs[std::max(ra, rb)].parent = std::min(ra, rb);
}

/// The next 64 pixels of `row` from `x` as bits, pixel x + i at bit i;
/// pixels past the end are light.
uint64_t Pack(std::span<const uint8_t> row, std::size_t x) {
  uint64_t bits = 0;
  for (std::size_t byte = 0; byte < 8 && x < row.size(); ++byte, x += 8) {
    uint64_t pixels = 0;
    std::memcpy(&pixels, &row[x], std::min<std::size_t>(8, row.size() - x));
    bits |= ((pixels * 0x0102040810204080ULL) >> 56U) << (8 * byte);
  }
  return bits;
}

/// Adds the runs of one row of pixels that are 0 or 1. Every border between
/// light and dark is one set bit, so the work follows the borders.
void AddRuns(std::span<const uint8_t> row, int32_t y, std::vector<Run>& runs) {
  uint64_t last = 0;
  bool open = false;
  for (std::size_t x = 0; x < row.size(); x += 64) {
    const uint64_t dark = Pack(row, x);
    uint64_t borders = dark ^ ((dark << 1U) | last);
    last = dark >> 63U;
    for (; borders != 0; borders &= borders - 1) {
      const auto at = static_cast<int32_t>(x) + std::countr_zero(borders);
      if (open) {
        runs.back().to = at;
        open = false;
        continue;
      }
      runs.push_back({
          .y = y,
          .from = at,
          .to = static_cast<int32_t>(row.size()),
          .parent = static_cast<uint32_t>(runs.size()),
      });
      open = true;
    }
  }
}

/// Joins the runs [above, row) of one row with the runs [row, end) of the
/// next one where they touch, corners included.
void JoinRows(std::vector<Run>& runs, uint32_t above, uint32_t row) {
  for (uint32_t i = row; i < runs.size(); ++i) {
    while (above < row && runs[above].to < runs[i].from) {
      ++above;
    }
    for (uint32_t j = above; j < row && runs[j].from <= runs[i].to; ++j) {
      Join(runs, i, j);
    }
  }
}

void Include(Component& c, const Run& run) {
  const int64_t n = run.to - run.from;
  c.min_x = std::min(c.min_x, run.from);
  c.max_x = std::max(c.max_x, run.to - 1);
  c.max_y = run.y;
  c.area += n;
  c.cx += static_cast<double>(n * (int64_t{run.from} + run.to)) / 2;
  c.cy += static_cast<double>(n) * (run.y + 0.5);
}

/// The components of joined `runs`, in reading order of their first pixel.
std::vector<Component> Collect(std::vector<Run>& runs) {
  std::vector<Component> out;
  std::vector<std::size_t> slot(runs.size());
  for (uint32_t i = 0; i < runs.size(); ++i) {
    const uint32_t root = Root(runs, i);
    const Run& run = runs[i];
    if (root == i) {
      slot[i] = out.size();
      out.push_back({
          .min_x = run.from,
          .min_y = run.y,
          .max_x = run.to - 1,
          .max_y = run.y,
      });
    }
    Include(out[slot[root]], run);
  }
  return out;
}

}

std::vector<Component> LabelDark(const std::vector<uint8_t>& binary, int width,
                                 int height, std::size_t limit) {
  const auto w = static_cast<std::size_t>(width);
  std::vector<Run> runs;
  uint32_t above = 0;
  for (int32_t y = 0; y < height; ++y) {
    const auto row = static_cast<uint32_t>(runs.size());
    AddRuns(std::span(binary).subspan(static_cast<std::size_t>(y) * w, w), y,
            runs);
    JoinRows(runs, above, row);
    above = row;
  }
  std::vector<Component> out = Collect(runs);
  for (Component& c : out) {
    c.cx /= static_cast<double>(c.area);
    c.cy /= static_cast<double>(c.area);
  }
  if (out.size() > limit) {
    std::nth_element(
        out.begin(), out.begin() + static_cast<long>(limit), out.end(),
        [](const Component& a, const Component& b) { return a.area > b.area; });
    out.resize(limit);
  }
  return out;
}

}
