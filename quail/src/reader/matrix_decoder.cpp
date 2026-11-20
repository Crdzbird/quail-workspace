/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/matrix_decoder.h"

#include <algorithm>
#include <array>
#include <bit>
#include <cstddef>
#include <cstdint>
#include <set>
#include <span>
#include <utility>
#include <vector>

#include "encoder/symbol_matrix.h"
#include "encoder/tables.h"
#include "reader/rs_decoder.h"
#include "roles/roles.h"

namespace quail::reader {
namespace {

using encoder::EccLevel;

struct Grid {
  std::span<const uint8_t> m;
  int size = 0;
};

uint32_t At(const Grid& g, int x, int y) {
  return g.m[(static_cast<std::size_t>(y) * static_cast<std::size_t>(g.size)) +
             static_cast<std::size_t>(x)] != 0
             ? 1U
             : 0U;
}

constexpr std::array<int, 15> kFormatX = {
    8, 8, 8, 8, 8, 8, 8, 8, 7, 5, 4, 3, 2, 1, 0,
};

constexpr std::array<int, 15> kFormatY = {
    0, 1, 2, 3, 4, 5, 7, 8, 8, 8, 8, 8, 8, 8, 8,
};

uint32_t FormatCopy(const Grid& g, bool second) {
  uint32_t w = 0;
  for (int i = 0; i < 15; ++i) {
    int x = kFormatX.at(static_cast<std::size_t>(i));
    int y = kFormatY.at(static_cast<std::size_t>(i));
    if (second) {
      x = i < 8 ? g.size - 1 - i : 8;
      y = i < 8 ? 8 : g.size - 15 + i;
    }
    w |= At(g, x, y) << static_cast<uint32_t>(i);
  }
  return w;
}

uint32_t VersionCopy(const Grid& g, bool transposed) {
  uint32_t w = 0;
  for (int i = 0; i < 18; ++i) {
    const int a = g.size - 11 + (i % 3);
    const int b = i / 3;
    w |= (transposed ? At(g, b, a) : At(g, a, b)) << static_cast<uint32_t>(i);
  }
  return w;
}

void ReadStream(const Grid& g, int version, int mask,
                std::span<const uint8_t> hidden, std::vector<uint8_t>& stream,
                std::set<std::size_t>& erased) {
  const std::size_t total = stream.size();
  const auto info = roles::Classify(version);
  for (int y = 0; y < g.size; ++y) {
    for (int x = 0; x < g.size; ++x) {
      const auto i =
          (static_cast<std::size_t>(y) * static_cast<std::size_t>(g.size)) +
          static_cast<std::size_t>(x);
      const auto& m = info[i];
      if (m.role != roles::Role::kData || m.codeword < 0 ||
          std::cmp_greater_equal(m.codeword, total)) {
        continue;
      }
      const uint32_t bit =
          At(g, x, y) ^ (encoder::MaskInverts(mask, x, y) ? 1U : 0U);
      stream[static_cast<std::size_t>(m.codeword)] |=
          static_cast<uint8_t>(bit << m.bit);
      if (!hidden.empty() && hidden[i] != 0) {
        erased.insert(static_cast<std::size_t>(m.codeword));
      }
    }
  }
}

void Deinterleave(const std::vector<uint8_t>& stream,
                  const std::set<std::size_t>& erased, std::size_t ecc_len,
                  std::vector<std::vector<uint8_t>>& parts,
                  std::vector<std::vector<int>>& erasures) {
  const std::size_t total = stream.size();
  const std::size_t blocks = parts.size();
  const std::size_t short_blocks = blocks - (total % blocks);
  const std::size_t short_data = (total / blocks) - ecc_len;
  std::size_t k = 0;
  const auto take = [&](std::size_t b) {
    if (erased.contains(k)) {
      erasures[b].push_back(static_cast<int>(parts[b].size()));
    }
    parts[b].push_back(stream[k++]);
  };
  for (std::size_t column = 0; column <= short_data; ++column) {
    for (std::size_t b = 0; b < blocks; ++b) {
      if (column < short_data + (b < short_blocks ? 0 : 1)) {
        take(b);
      }
    }
  }
  for (std::size_t column = 0; column < ecc_len; ++column) {
    for (std::size_t b = 0; b < blocks; ++b) {
      take(b);
    }
  }
}

bool ReadInfo(const Grid& g, int version, EccLevel& ecc, int& mask) {
  if (!DecodeFormat(FormatCopy(g, false), ecc, mask) &&
      !DecodeFormat(FormatCopy(g, true), ecc, mask)) {
    return false;
  }
  return version < 7 || DecodeVersion(VersionCopy(g, false)) == version ||
         DecodeVersion(VersionCopy(g, true)) == version;
}

}

bool DecodeFormat(uint32_t read, EccLevel& ecc, int& mask) {
  int best = 4;
  for (int e = 0; e < 4; ++e) {
    for (int m = 0; m < 8; ++m) {
      const auto level = static_cast<EccLevel>(e);
      const int d = std::popcount(read ^ encoder::FormatWord(level, m));
      if (d < best) {
        best = d;
        ecc = level;
        mask = m;
      }
    }
  }
  return best <= 3;
}

int DecodeVersion(uint32_t read) {
  int best = 4;
  int version = 0;
  for (int v = 7; v <= 40; ++v) {
    const int d = std::popcount(read ^ encoder::VersionWord(v));
    if (d < best) {
      best = d;
      version = v;
    }
  }
  return version;
}

bool DecodeMatrix(std::span<const uint8_t> modules, int size,
                  std::span<const uint8_t> hidden, MatrixResult& out) {
  const int version = (size - 17) / 4;
  const auto cells =
      static_cast<std::size_t>(size) * static_cast<std::size_t>(size);
  if (version < 1 || version > 40 || (size - 17) % 4 != 0 ||
      modules.size() != cells || (!hidden.empty() && hidden.size() != cells)) {
    return false;
  }
  const Grid g{.m = modules, .size = size};
  EccLevel ecc = EccLevel::kLow;
  int mask = 0;
  if (!ReadInfo(g, version, ecc, mask)) {
    return false;
  }
  const auto total =
      static_cast<std::size_t>(encoder::NumRawDataModules(version) / 8);
  std::vector<uint8_t> stream(total, 0);
  std::set<std::size_t> erased;
  ReadStream(g, version, mask, hidden, stream, erased);
  const auto blocks =
      static_cast<std::size_t>(encoder::NumBlocks(ecc, version));
  const auto ecc_len =
      static_cast<std::size_t>(encoder::EccCodewordsPerBlock(ecc, version));
  std::vector<std::vector<uint8_t>> parts(blocks);
  std::vector<std::vector<int>> erasures(blocks);
  Deinterleave(stream, erased, ecc_len, parts, erasures);
  out = MatrixResult{};
  out.version = version;
  out.ecc = ecc;
  out.mask = mask;
  for (std::size_t b = 0; b < blocks; ++b) {
    const int used =
        RsCorrect(parts[b], static_cast<int>(ecc_len), erasures[b]);
    if (used < 0) {
      return false;
    }
    out.worst_used = std::max(out.worst_used, used);
    out.data.insert(out.data.end(), parts[b].begin(),
                    parts[b].end() - static_cast<long>(ecc_len));
  }
  out.worst_ecc = static_cast<int>(ecc_len);
  return true;
}

}
