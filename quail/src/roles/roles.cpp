/* SPDX-License-Identifier: Apache-2.0 */
#include "roles/roles.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <cstdlib>

#include "encoder/tables.h"

namespace quail::roles {
namespace {

class Grid {
 public:
  explicit Grid(int version)
      : size_(encoder::SymbolSize(version)),
        cells_(static_cast<std::size_t>(size_ * size_)),
        set_(static_cast<std::size_t>(size_ * size_), 0) {}

  [[nodiscard]] int size() const { return size_; }

  void Mark(int x, int y, Role role, int group) {
    if (!Inside(x, y)) {
      return;
    }
    const std::size_t i = Index(x, y);
    cells_.at(i) = {
        .role = role,
        .group = static_cast<uint8_t>(group),
        .bit = 0,
        .codeword = -1,
    };
    set_.at(i) = 1;
  }

  [[nodiscard]] bool IsSet(int x, int y) const {
    return !Inside(x, y) || set_.at(Index(x, y)) != 0;
  }

  ModuleInfo& At(int x, int y) { return cells_.at(Index(x, y)); }

  std::vector<ModuleInfo> Release() { return std::move(cells_); }

 private:
  [[nodiscard]] bool Inside(int x, int y) const {
    return x >= 0 && y >= 0 && x < size_ && y < size_;
  }

  [[nodiscard]] std::size_t Index(int x, int y) const {
    return (static_cast<std::size_t>(y) * static_cast<std::size_t>(size_)) +
           static_cast<std::size_t>(x);
  }

  int size_;
  std::vector<ModuleInfo> cells_;
  std::vector<uint8_t> set_;
};

void MarkFinder(Grid& g, int cx, int cy, int group) {
  for (int dy = -4; dy <= 4; ++dy) {
    for (int dx = -4; dx <= 4; ++dx) {
      const int x = cx + dx;
      const int y = cy + dy;
      if (x < 0 || y < 0 || x >= g.size() || y >= g.size()) {
        continue;
      }
      const int ring = std::max(std::abs(dx), std::abs(dy));
      if (ring == 4) {
        g.Mark(x, y, Role::kSeparator, group);
        continue;
      }
      g.Mark(x, y, ring <= 1 ? Role::kFinderBall : Role::kFinderFrame, group);
    }
  }
}

void MarkFormat(Grid& g) {
  const int s = g.size();
  for (int i = 0; i <= 8; ++i) {
    if (i != 6) {
      g.Mark(8, i, Role::kFormat, 0);
      g.Mark(i, 8, Role::kFormat, 0);
    }
  }
  for (int i = 0; i < 8; ++i) {
    g.Mark(s - 1 - i, 8, Role::kFormat, 1);
  }
  for (int i = 0; i < 7; ++i) {
    g.Mark(8, s - 1 - i, Role::kFormat, 1);
  }
  g.Mark(8, s - 8, Role::kDarkModule, 0);
}

void MarkVersion(Grid& g, int version) {
  if (version < 7) {
    return;
  }
  for (int i = 0; i < 18; ++i) {
    const int a = g.size() - 11 + (i % 3);
    const int b = i / 3;
    g.Mark(a, b, Role::kVersion, 0);
    g.Mark(b, a, Role::kVersion, 1);
  }
}

void MarkAlignment(Grid& g, int version) {
  const std::vector<int> positions = encoder::AlignmentPositions(version);
  const std::size_t last = positions.empty() ? 0 : positions.size() - 1;
  int group = 0;
  for (std::size_t i = 0; i < positions.size(); ++i) {
    for (std::size_t j = 0; j < positions.size(); ++j) {
      if ((i == 0 && j == 0) || (i == 0 && j == last) ||
          (i == last && j == 0)) {
        continue;
      }
      for (int dy = -2; dy <= 2; ++dy) {
        for (int dx = -2; dx <= 2; ++dx) {
          const bool centre = dx == 0 && dy == 0;
          g.Mark(positions[i] + dx, positions[j] + dy,
                 centre ? Role::kAlignmentBall : Role::kAlignmentFrame, group);
        }
      }
      ++group;
    }
  }
}

void MarkTiming(Grid& g) {
  for (int i = 8; i < g.size() - 8; ++i) {
    if (!g.IsSet(6, i)) {
      g.Mark(6, i, Role::kTiming, 0);
    }
    if (!g.IsSet(i, 6)) {
      g.Mark(i, 6, Role::kTiming, 1);
    }
  }
}

void AssignCodewords(Grid& g, int version) {
  const int s = g.size();
  const int total_bits = (encoder::NumRawDataModules(version) / 8) * 8;
  int bit = 0;
  for (int right = s - 1; right >= 1; right -= 2) {
    if (right == 6) {
      right = 5;
    }
    const bool upward = ((static_cast<unsigned>(right) + 1U) & 2U) == 0U;
    for (int step = 0; step < s; ++step) {
      const int y = upward ? s - 1 - step : step;
      for (int j = 0; j < 2; ++j) {
        const int x = right - j;
        if (g.IsSet(x, y)) {
          continue;
        }
        ModuleInfo& info = g.At(x, y);
        info.role = Role::kData;
        if (bit < total_bits) {
          info.codeword = static_cast<int16_t>(bit / 8);
          info.bit = static_cast<uint8_t>(7 - (bit % 8));
        }
        ++bit;
      }
    }
  }
}

}

bool IsFunction(Role role) { return role != Role::kData; }

std::vector<ModuleInfo> Classify(int version) {
  Grid g(version);
  const int s = g.size();
  MarkFinder(g, 3, 3, 0);
  MarkFinder(g, s - 4, 3, 1);
  MarkFinder(g, 3, s - 4, 2);
  MarkFormat(g);
  MarkVersion(g, version);
  MarkAlignment(g, version);
  MarkTiming(g);
  AssignCodewords(g, version);
  return g.Release();
}

}
