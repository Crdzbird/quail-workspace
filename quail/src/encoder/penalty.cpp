/* SPDX-License-Identifier: Apache-2.0 */
#include "penalty.h"

#include <algorithm>
#include <array>
#include <bit>
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <vector>

namespace quail::encoder {
namespace {

/// One row or column of a symbol as bits, module i at bit i, in `W` words.
/// Bits past the symbol are 0 and shifts bring in 0, so everything outside
/// the symbol reads light.
template <std::size_t W>
struct Line {
  std::array<uint64_t, W> words{};
};

template <std::size_t W>
void Set(Line<W>& line, std::size_t i, bool value) {
  const uint64_t bit = uint64_t{1} << (i % 64);
  uint64_t& word = line.words[i / 64];
  word = value ? word | bit : word & ~bit;
}

template <std::size_t W>
bool Any(const Line<W>& line) {
  return std::ranges::any_of(line.words, [](uint64_t w) { return w != 0; });
}

template <std::size_t W>
int Count(const Line<W>& line) {
  int n = 0;
  for (const uint64_t w : line.words) {
    n += std::popcount(w);
  }
  return n;
}

template <std::size_t W>
Line<W> operator&(Line<W> a, const Line<W>& b) {
  for (std::size_t i = 0; i < W; ++i) {
    a.words[i] &= b.words[i];
  }
  return a;
}

template <std::size_t W>
Line<W> operator|(Line<W> a, const Line<W>& b) {
  for (std::size_t i = 0; i < W; ++i) {
    a.words[i] |= b.words[i];
  }
  return a;
}

template <std::size_t W>
Line<W> operator^(Line<W> a, const Line<W>& b) {
  for (std::size_t i = 0; i < W; ++i) {
    a.words[i] ^= b.words[i];
  }
  return a;
}

template <std::size_t W>
Line<W> operator~(Line<W> a) {
  for (uint64_t& w : a.words) {
    w = ~w;
  }
  return a;
}

/// Bit i of the result is bit i + n of `a` (n from 1 to 63).
template <std::size_t W>
Line<W> Ahead(const Line<W>& a, unsigned n) {
  Line<W> out;
  for (std::size_t i = 0; i < W; ++i) {
    const uint64_t next = i + 1 < W ? a.words[i + 1] << (64U - n) : 0;
    out.words[i] = (a.words[i] >> n) | next;
  }
  return out;
}

/// Bit i of the result is bit i - n of `a` (n from 1 to 63).
template <std::size_t W>
Line<W> Behind(const Line<W>& a, unsigned n) {
  Line<W> out;
  for (std::size_t i = 0; i < W; ++i) {
    const uint64_t last = i > 0 ? a.words[i - 1] >> (64U - n) : 0;
    out.words[i] = (a.words[i] << n) | last;
  }
  return out;
}

/// The bits of the first `count` modules.
template <std::size_t W>
Line<W> FirstModules(std::size_t count) {
  Line<W> out;
  for (std::size_t i = 0; i < count; ++i) {
    Set(out, i, true);
  }
  return out;
}

/// Scores the finder-like runs of `line` three or more modules wide (the
/// ratio 1:1:3:1:1 with a light area four times as wide on one side) by
/// walking its runs.
template <std::size_t W>
int WideFinders(const Line<W>& line) {
  std::vector<std::size_t> runs;
  const auto dark = [&](std::size_t i) {
    return ((line.words[i / 64] >> (i % 64)) & 1U) != 0;
  };
  for (std::size_t i = 0; i < 64 * W; ++i) {
    if (i == 0 || dark(i) != dark(i - 1)) {
      runs.push_back(0);
    }
    ++runs.back();
  }
  int score = 0;
  for (std::size_t k = dark(0) ? 0 : 1; k + 4 < runs.size(); k += 2) {
    const std::size_t n = runs[k];
    const bool core = n > 2 && runs[k + 1] == n && runs[k + 2] == 3 * n &&
                      runs[k + 3] == n && runs[k + 4] == n;
    const bool before = k <= 1 || runs[k - 1] >= 4 * n;
    const bool after = k + 6 >= runs.size() || runs[k + 5] >= 4 * n;
    score += core && (before || after) ? 40 : 0;
  }
  return score;
}

/// Finder-like patterns (N3) of `line`, one and two modules wide by
/// comparing the line with shifted copies, wider ones by their runs when the
/// line has nine dark modules after three light ones.
template <std::size_t W>
int FinderPenalty(const Line<W>& line) {
  const Line<W> edge = ~Behind(line, 1);
  const Line<W> two = line & Ahead(line, 1);
  const Line<W> any2 = line | Ahead(line, 1);
  const Line<W> three = two & Ahead(line, 2);
  const Line<W> one_wide = edge & line & ~Ahead(line, 1) & Ahead(three, 2) &
                           ~Ahead(line, 5) & Ahead(line, 6) & ~Ahead(line, 7);
  const Line<W> any4 = any2 | Ahead(any2, 2);
  const Line<W> last2 = line | Behind(line, 1);
  const Line<W> last4 = last2 | Behind(last2, 2);
  int found = 0;
  if (Any(one_wide)) {
    const Line<W> clear = ~Behind(last4, 1) | ~Ahead(any4, 7);
    found += Count(one_wide & clear);
  }
  const Line<W> six = three & Ahead(three, 3);
  const Line<W> two_wide = edge & two & ~Ahead(any2, 2) & Ahead(six, 4) &
                           ~Ahead(any2, 10) & Ahead(two, 12) & ~Ahead(line, 14);
  if (Any(two_wide)) {
    const Line<W> any8 = any4 | Ahead(any4, 4);
    const Line<W> last8 = last4 | Behind(last4, 4);
    const Line<W> clear = ~Behind(last8, 1) | ~Ahead(any8, 14);
    found += Count(two_wide & clear);
  }
  const Line<W> wider = six & Ahead(three, 6) & edge & ~Behind(any2, 3);
  return (40 * found) + (Any(wider) ? WideFinders(line) : 0);
}

/// N1 (five or more equal modules in a row) and N3 of one line. `starts`
/// marks the modules a run of five can start at.
template <std::size_t W>
int LinePenalty(const Line<W>& line, const Line<W>& starts) {
  const Line<W> same = ~(line ^ Ahead(line, 1));
  const Line<W> pairs = same & Ahead(same, 1);
  const Line<W> fives = pairs & Ahead(pairs, 2) & starts;
  return Count(fives) + (2 * Count(fives & ~Behind(fives, 1))) +
         FinderPenalty(line);
}

/// A symbol as bits, by rows and by columns, without and with a mask.
template <std::size_t W>
class Board {
 public:
  explicit Board(const Matrix& matrix)
      : size_(static_cast<std::size_t>(matrix.size())),
        starts_(FirstModules<W>(size_ - 4)),
        squares_(FirstModules<W>(size_ - 1)) {
    for (std::size_t y = 0; y < size_; ++y) {
      for (std::size_t x = 0; x < size_; ++x) {
        const std::size_t i = (y * size_) + x;
        const uint64_t dark = matrix.modules()[i];
        const uint64_t free = matrix.functions()[i] ^ 1U;
        rows_[y].words[x / 64] |= dark << (x % 64);
        columns_[x].words[y / 64] |= dark << (y % 64);
        free_rows_[y].words[x / 64] |= free << (x % 64);
        free_columns_[x].words[y / 64] |= free << (y % 64);
      }
    }
  }

  int Penalty(int mask, EccLevel ecc) {
    const Period across = Inverted(mask, true);
    const Period down = Inverted(mask, false);
    for (std::size_t i = 0; i < size_; ++i) {
      masked_rows_[i] = rows_[i] ^ (free_rows_[i] & across[i % 12]);
      masked_columns_[i] = columns_[i] ^ (free_columns_[i] & down[i % 12]);
    }
    const auto draw = [&](int x, int y, bool d) {
      const auto column = static_cast<std::size_t>(x);
      const auto row = static_cast<std::size_t>(y);
      Set(masked_rows_[row], column, d);
      Set(masked_columns_[column], row, d);
    };
    VisitFormat(static_cast<int>(size_), ecc, mask, draw);
    return Score();
  }

 private:
  using Lines = std::array<Line<W>, 177>;

  using Period = std::array<Line<W>, 12>;

  /// The modules mask `mask` inverts in the first 12 rows or columns. Every
  /// mask repeats after 12 modules both ways, so 12 bits give a whole line.
  static Period Inverted(int mask, bool rows) {
    constexpr uint64_t kRepeat = 0x1001001001001001ULL;
    Period out;
    for (int line = 0; line < 12; ++line) {
      uint64_t twelve = 0;
      for (int i = 0; i < 12; ++i) {
        const bool inverts =
            rows ? MaskInverts(mask, i, line) : MaskInverts(mask, line, i);
        twelve |= uint64_t{inverts ? 1U : 0U} << static_cast<unsigned>(i);
      }
      for (std::size_t w = 0; w < W; ++w) {
        const std::size_t turn = (w * 64) % 12;
        out.at(static_cast<std::size_t>(line)).words[w] =
            (((twelve >> turn) | (twelve << (12 - turn))) & 0xFFFU) * kRepeat;
      }
    }
    return out;
  }

  [[nodiscard]] int Score() const {
    int score = 0;
    int dark = 0;
    Line<W> below = masked_rows_[0] ^ Ahead(masked_rows_[0], 1);
    for (std::size_t i = 0; i < size_; ++i) {
      score += LinePenalty(masked_rows_[i], starts_);
      score += LinePenalty(masked_columns_[i], starts_);
      dark += Count(masked_rows_[i]);
      if (i + 1 < size_) {
        const Line<W> edges = below;
        below = masked_rows_[i + 1] ^ Ahead(masked_rows_[i + 1], 1);
        const Line<W> changed = masked_rows_[i] ^ masked_rows_[i + 1];
        score += 3 * Count(~(edges | below | changed) & squares_);
      }
    }
    const int total = std::max(1, static_cast<int>(size_ * size_));
    return score + (10 * (std::abs((20 * dark) - (10 * total)) / total));
  }

  std::size_t size_;
  Line<W> starts_;
  Line<W> squares_;
  Lines rows_{};
  Lines columns_{};
  Lines free_rows_{};
  Lines free_columns_{};
  Lines masked_rows_{};
  Lines masked_columns_{};
};

template <std::size_t W>
std::array<int, 8> Score(const Matrix& matrix, EccLevel ecc) {
  Board<W> board(matrix);
  std::array<int, 8> out{};
  for (int mask = 0; mask < 8; ++mask) {
    out.at(static_cast<std::size_t>(mask)) = board.Penalty(mask, ecc);
  }
  return out;
}

}

std::array<int, 8> MaskPenalties(const Matrix& matrix, EccLevel ecc) {
  if (matrix.size() <= 64) {
    return Score<1>(matrix, ecc);
  }
  return matrix.size() <= 128 ? Score<2>(matrix, ecc) : Score<3>(matrix, ecc);
}

}
