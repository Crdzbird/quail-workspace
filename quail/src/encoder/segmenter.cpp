/* SPDX-License-Identifier: Apache-2.0 */
#include "segmenter.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <limits>
#include <string>
#include <vector>

#include "segments.h"
#include "tables.h"

namespace quail::encoder {
namespace {

constexpr int kModes = 3;
constexpr std::array<Mode, kModes> kOrder = {
    Mode::kByte,
    Mode::kAlphanumeric,
    Mode::kNumeric,
};
constexpr int64_t kInfinity = std::numeric_limits<int64_t>::max() / 4;

int64_t CharCost(std::size_t mode, const CodePoint& point) {
  switch (kOrder.at(mode)) {
    case Mode::kByte:
      return 48LL * point.length;
    case Mode::kAlphanumeric:
      return AlphanumericIndex(point.value) >= 0 ? 33 : kInfinity;
    case Mode::kNumeric:
      return IsNumeric(point.value) ? 20 : kInfinity;
    case Mode::kEci:
    case Mode::kKanji:
      return kInfinity;
  }
  return kInfinity;
}

using Costs = std::array<int64_t, kModes>;

void Relax(const Costs& previous, std::size_t m, int64_t header, int64_t own,
           int64_t& cost, int8_t& from) {
  for (std::size_t p = 0; p < kModes; ++p) {
    if (previous.at(p) >= kInfinity) {
      continue;
    }
    const int64_t candidate = previous.at(p) + (p == m ? 0 : header) + own;
    if (candidate < cost) {
      cost = candidate;
      from = static_cast<int8_t>(p);
    }
  }
}

std::vector<std::size_t> Backtrack(
    const std::vector<Costs>& cost,
    const std::vector<std::array<int8_t, kModes>>& from) {
  const std::size_t n = cost.size();
  std::vector<std::size_t> modes(n, 0);
  if (n == 0) {
    return modes;
  }
  std::size_t best = 0;
  for (std::size_t m = 1; m < kModes; ++m) {
    if (cost[n - 1].at(m) < cost[n - 1].at(best)) {
      best = m;
    }
  }
  for (std::size_t i = n; i-- > 0;) {
    modes[i] = best;
    if (i > 0) {
      best = static_cast<std::size_t>(static_cast<uint8_t>(from[i].at(best)));
    }
  }
  return modes;
}

std::vector<std::size_t> ChooseModes(std::span<const CodePoint> points,
                                     int version) {
  Costs header{};
  for (std::size_t m = 0; m < kModes; ++m) {
    header.at(m) = 6LL * (4 + CharCountBits(kOrder.at(m), version));
  }
  const std::size_t n = points.size();
  std::vector<Costs> cost(n);
  std::vector<std::array<int8_t, kModes>> from(n);
  for (std::size_t i = 0; i < n; ++i) {
    for (std::size_t m = 0; m < kModes; ++m) {
      const int64_t own = CharCost(m, points[i]);
      cost[i].at(m) = kInfinity;
      from[i].at(m) = -1;
      if (own < kInfinity && i == 0) {
        cost[i].at(m) = header.at(m) + own;
      }
      if (own < kInfinity && i > 0) {
        Relax(cost[i - 1], m, header.at(m), own, cost[i].at(m), from[i].at(m));
      }
    }
  }
  return Backtrack(cost, from);
}

Segment MakeRun(Mode mode, std::span<const uint8_t> run) {
  const std::string text(run.begin(), run.end());
  switch (mode) {
    case Mode::kNumeric:
      return MakeNumeric(text);
    case Mode::kAlphanumeric:
      return MakeAlphanumeric(text);
    case Mode::kByte:
    case Mode::kEci:
    case Mode::kKanji:
      return MakeBytes(run);
  }
  return MakeBytes(run);
}

}

std::vector<Segment> SegmentOptimally(std::span<const uint8_t> bytes,
                                      std::span<const CodePoint> points,
                                      int version) {
  const std::vector<std::size_t> modes = ChooseModes(points, version);
  std::vector<Segment> segments;
  std::size_t start = 0;
  std::size_t offset = 0;
  for (std::size_t i = 0; i < points.size(); ++i) {
    const auto length = static_cast<std::size_t>(points[i].length);
    const bool last = i + 1 == points.size();
    if (last || modes[i + 1] != modes[i]) {
      const std::size_t end = offset + length;
      segments.push_back(
          MakeRun(kOrder.at(modes[i]), bytes.subspan(start, end - start)));
      start = end;
    }
    offset += length;
  }
  return segments;
}

}
