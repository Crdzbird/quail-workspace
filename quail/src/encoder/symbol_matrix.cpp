/* SPDX-License-Identifier: Apache-2.0 */
#include "symbol_matrix.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <vector>

#include "tables.h"

namespace quail::encoder {
namespace {

bool Bit(uint32_t value, int index) {
  return ((value >> static_cast<unsigned>(index)) & 1U) != 0;
}

uint32_t FormatWord(EccLevel ecc, int mask) {
  const auto data = (static_cast<uint32_t>(FormatBits(ecc)) << 3U) |
                    static_cast<uint32_t>(mask);
  uint32_t remainder = data;
  for (int i = 0; i < 10; ++i) {
    remainder = (remainder << 1U) ^ ((remainder >> 9U) * 0x537U);
  }
  return ((data << 10U) | remainder) ^ 0x5412U;
}

uint32_t VersionWord(int version) {
  const auto data = static_cast<uint32_t>(version);
  uint32_t remainder = data;
  for (int i = 0; i < 12; ++i) {
    remainder = (remainder << 1U) ^ ((remainder >> 11U) * 0x1F25U);
  }
  return (data << 12U) | remainder;
}

}

bool MaskInverts(int mask, int x, int y) {
  switch (mask) {
    case 0:
      return (x + y) % 2 == 0;
    case 1:
      return y % 2 == 0;
    case 2:
      return x % 3 == 0;
    case 3:
      return (x + y) % 3 == 0;
    case 4:
      return ((x / 3) + (y / 2)) % 2 == 0;
    case 5:
      return ((x * y) % 2) + ((x * y) % 3) == 0;
    case 6:
      return (((x * y) % 2) + ((x * y) % 3)) % 2 == 0;
    case 7:
      return (((x + y) % 2) + ((x * y) % 3)) % 2 == 0;
    default:
      return false;
  }
}

Matrix::Matrix(int version)
    : version_(version),
      size_(SymbolSize(version)),
      dark_(static_cast<std::size_t>(size_ * size_), 0),
      function_(static_cast<std::size_t>(size_ * size_), 0) {
  DrawFunctionPatterns();
}

std::size_t Matrix::Index(int x, int y) const {
  return (static_cast<std::size_t>(y) * static_cast<std::size_t>(size_)) +
         static_cast<std::size_t>(x);
}

bool Matrix::dark(int x, int y) const { return dark_[Index(x, y)] != 0; }

bool Matrix::function(int x, int y) const {
  return function_[Index(x, y)] != 0;
}

void Matrix::Set(int x, int y, bool dark) { dark_[Index(x, y)] = dark ? 1 : 0; }

void Matrix::SetFunction(int x, int y, bool dark) {
  Set(x, y, dark);
  function_[Index(x, y)] = 1;
}

void Matrix::DrawFunctionPatterns() {
  for (int i = 0; i < size_; ++i) {
    SetFunction(6, i, i % 2 == 0);
    SetFunction(i, 6, i % 2 == 0);
  }
  DrawFinder(3, 3);
  DrawFinder(size_ - 4, 3);
  DrawFinder(3, size_ - 4);
  const std::vector<int> positions = AlignmentPositions(version_);
  const std::size_t count = positions.size();
  for (std::size_t i = 0; i < count; ++i) {
    for (std::size_t j = 0; j < count; ++j) {
      const bool corner = (i == 0 && j == 0) || (i == 0 && j == count - 1) ||
                          (i == count - 1 && j == 0);
      if (!corner) {
        DrawAlignment(positions[i], positions[j]);
      }
    }
  }
  DrawFormat(EccLevel::kLow, 0);
  DrawVersion();
}

void Matrix::DrawFinder(int cx, int cy) {
  for (int dy = -4; dy <= 4; ++dy) {
    for (int dx = -4; dx <= 4; ++dx) {
      const int x = cx + dx;
      const int y = cy + dy;
      if (x < 0 || x >= size_ || y < 0 || y >= size_) {
        continue;
      }
      const int ring = std::max(std::abs(dx), std::abs(dy));
      SetFunction(x, y, ring != 2 && ring != 4);
    }
  }
}

void Matrix::DrawAlignment(int cx, int cy) {
  for (int dy = -2; dy <= 2; ++dy) {
    for (int dx = -2; dx <= 2; ++dx) {
      SetFunction(cx + dx, cy + dy, std::max(std::abs(dx), std::abs(dy)) != 1);
    }
  }
}

void Matrix::DrawFormat(EccLevel ecc, int mask) {
  const uint32_t word = FormatWord(ecc, mask);
  for (int i = 0; i <= 5; ++i) {
    SetFunction(8, i, Bit(word, i));
  }
  SetFunction(8, 7, Bit(word, 6));
  SetFunction(8, 8, Bit(word, 7));
  SetFunction(7, 8, Bit(word, 8));
  for (int i = 9; i < 15; ++i) {
    SetFunction(14 - i, 8, Bit(word, i));
  }
  for (int i = 0; i < 8; ++i) {
    SetFunction(size_ - 1 - i, 8, Bit(word, i));
  }
  for (int i = 8; i < 15; ++i) {
    SetFunction(8, size_ - 15 + i, Bit(word, i));
  }
  SetFunction(8, size_ - 8, true);
}

void Matrix::DrawVersion() {
  if (version_ < 7) {
    return;
  }
  const uint32_t word = VersionWord(version_);
  for (int i = 0; i < 18; ++i) {
    const int a = size_ - 11 + (i % 3);
    const int b = i / 3;
    SetFunction(a, b, Bit(word, i));
    SetFunction(b, a, Bit(word, i));
  }
}

void Matrix::PlaceCodewords(std::span<const uint8_t> codewords) {
  const std::size_t total = codewords.size() * 8;
  std::size_t bit = 0;
  for (int right = size_ - 1; right >= 1; right -= 2) {
    if (right == 6) {
      right = 5;
    }
    const bool upward = ((static_cast<unsigned>(right) + 1U) & 2U) == 0U;
    for (int step = 0; step < size_; ++step) {
      const int y = upward ? size_ - 1 - step : step;
      for (int j = 0; j < 2; ++j) {
        const int x = right - j;
        if (function(x, y) || bit >= total) {
          continue;
        }
        const uint8_t value = codewords[bit / 8];
        Set(x, y,
            ((static_cast<unsigned>(value) >> (7U - (bit % 8))) & 1U) != 0);
        ++bit;
      }
    }
  }
}

void Matrix::ApplyMask(int mask) {
  const auto apply = [this](auto inverts) {
    for (int y = 0; y < size_; ++y) {
      for (int x = 0; x < size_; ++x) {
        const std::size_t i = Index(x, y);
        if (function_[i] == 0 && inverts(x, y)) {
          dark_[i] ^= 1U;
        }
      }
    }
  };
  switch (mask) {
    case 0:
      apply([](int x, int y) { return (x + y) % 2 == 0; });
      return;
    case 1:
      apply([](int, int y) { return y % 2 == 0; });
      return;
    case 2:
      apply([](int x, int) { return x % 3 == 0; });
      return;
    case 3:
      apply([](int x, int y) { return (x + y) % 3 == 0; });
      return;
    default:
      apply([mask](int x, int y) { return MaskInverts(mask, x, y); });
      return;
  }
}

}
