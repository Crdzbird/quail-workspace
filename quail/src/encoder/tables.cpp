/* SPDX-License-Identifier: Apache-2.0 */
#include "tables.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <vector>

namespace quail::encoder {
namespace {

using LevelRow = std::array<uint8_t, kMaxVersion + 1>;

constexpr std::array<LevelRow, 4> kEccPerBlock = {
    {
        {
            0,  7,  10, 15, 20, 26, 18, 20, 24, 30, 18, 20, 24, 26,
            30, 22, 24, 28, 30, 28, 28, 28, 28, 30, 30, 26, 28, 30,
            30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30,
        },
        {
            0,  10, 16, 26, 18, 24, 16, 18, 22, 22, 26, 30, 22, 22,
            24, 24, 28, 28, 26, 26, 26, 26, 28, 28, 28, 28, 28, 28,
            28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28,
        },
        {
            0,  13, 22, 18, 26, 18, 24, 18, 22, 20, 24, 28, 26, 24,
            20, 30, 24, 28, 28, 26, 30, 28, 30, 30, 30, 30, 28, 30,
            30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30,
        },
        {
            0,  17, 28, 22, 16, 22, 28, 26, 26, 24, 28, 24, 28, 22,
            24, 24, 30, 28, 28, 26, 28, 30, 24, 30, 30, 30, 30, 30,
            30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30,
        },
    },
};

constexpr std::array<LevelRow, 4> kBlocks = {
    {
        {
            0,  1,  1,  1,  1,  1,  2,  2,  2,  2,  4,  4,  4,  4,
            4,  6,  6,  6,  6,  7,  8,  8,  9,  9,  10, 12, 12, 12,
            13, 14, 15, 16, 17, 18, 19, 19, 20, 21, 22, 24, 25,
        },
        {
            0,  1,  1,  1,  2,  2,  4,  4,  4,  5,  5,  5,  8,  9,
            9,  10, 10, 11, 13, 14, 16, 17, 17, 18, 20, 21, 23, 25,
            26, 28, 29, 31, 33, 35, 37, 38, 40, 43, 45, 47, 49,
        },
        {
            0,  1,  1,  2,  2,  4,  4,  6,  6,  8,  8,  8,  10, 12,
            16, 12, 17, 16, 18, 21, 20, 23, 23, 25, 27, 29, 34, 34,
            35, 38, 40, 43, 45, 48, 51, 53, 56, 59, 62, 65, 68,
        },
        {
            0,  1,  1,  2,  4,  4,  4,  5,  6,  8,  8,  11, 11, 16,
            16, 18, 16, 19, 21, 25, 25, 25, 34, 30, 32, 35, 37, 40,
            42, 45, 48, 51, 54, 57, 60, 63, 66, 70, 74, 77, 81,
        },
    },
};

constexpr std::array<std::array<uint8_t, 7>, kMaxVersion + 1> kAlignment = {
    {
        {},
        {},
        {6, 18},
        {6, 22},
        {6, 26},
        {6, 30},
        {6, 34},
        {6, 22, 38},
        {6, 24, 42},
        {6, 26, 46},
        {6, 28, 50},
        {6, 30, 54},
        {6, 32, 58},
        {6, 34, 62},
        {6, 26, 46, 66},
        {6, 26, 48, 70},
        {6, 26, 50, 74},
        {6, 30, 54, 78},
        {6, 30, 56, 82},
        {6, 30, 58, 86},
        {6, 34, 62, 90},
        {6, 28, 50, 72, 94},
        {6, 26, 50, 74, 98},
        {6, 30, 54, 78, 102},
        {6, 28, 54, 80, 106},
        {6, 32, 58, 84, 110},
        {6, 30, 58, 86, 114},
        {6, 34, 62, 90, 118},
        {6, 26, 50, 74, 98, 122},
        {6, 30, 54, 78, 102, 126},
        {6, 26, 52, 78, 104, 130},
        {6, 30, 56, 82, 108, 134},
        {6, 34, 60, 86, 112, 138},
        {6, 30, 58, 86, 114, 142},
        {6, 34, 62, 90, 118, 146},
        {6, 30, 54, 78, 102, 126, 150},
        {6, 24, 50, 76, 102, 128, 154},
        {6, 28, 54, 80, 106, 132, 158},
        {6, 32, 58, 84, 110, 136, 162},
        {6, 26, 54, 82, 110, 138, 166},
        {6, 30, 58, 86, 114, 142, 170},
    },
};

constexpr std::size_t Level(EccLevel ecc) {
  return static_cast<std::size_t>(ecc);
}

}

int SymbolSize(int version) { return (version * 4) + 17; }

int EccCodewordsPerBlock(EccLevel ecc, int version) {
  return kEccPerBlock.at(Level(ecc)).at(static_cast<std::size_t>(version));
}

int NumBlocks(EccLevel ecc, int version) {
  return kBlocks.at(Level(ecc)).at(static_cast<std::size_t>(version));
}

int NumRawDataModules(int version) {
  const int size = SymbolSize(version);
  int result = (size * size) - 192 - 31 - (2 * (size - 16));
  if (version >= 2) {
    const int per_axis = (version / 7) + 2;
    result -= (25 * ((per_axis * per_axis) - 3)) - (10 * (per_axis - 2));
  }
  if (version >= 7) {
    result -= 36;
  }
  return result;
}

int NumDataCodewords(EccLevel ecc, int version) {
  return (NumRawDataModules(version) / 8) -
         (EccCodewordsPerBlock(ecc, version) * NumBlocks(ecc, version));
}

std::vector<int> AlignmentPositions(int version) {
  std::vector<int> result;
  for (const uint8_t value : kAlignment.at(static_cast<std::size_t>(version))) {
    if (value != 0) {
      result.push_back(value);
    }
  }
  return result;
}

int VersionGroup(int version) {
  if (version <= 9) {
    return 0;
  }
  return version <= 26 ? 1 : 2;
}

int CharCountBits(Mode mode, int version) {
  const int group = VersionGroup(version);
  constexpr std::array<int, 3> kNumeric = {10, 12, 14};
  constexpr std::array<int, 3> kAlphanumeric = {9, 11, 13};
  constexpr std::array<int, 3> kByte = {8, 16, 16};
  constexpr std::array<int, 3> kKanji = {8, 10, 12};
  const auto index = static_cast<std::size_t>(group);
  switch (mode) {
    case Mode::kNumeric:
      return kNumeric.at(index);
    case Mode::kAlphanumeric:
      return kAlphanumeric.at(index);
    case Mode::kByte:
      return kByte.at(index);
    case Mode::kKanji:
      return kKanji.at(index);
    case Mode::kEci:
      return 0;
  }
  return 0;
}

int FormatBits(EccLevel ecc) {
  constexpr std::array<int, 4> kBits = {1, 0, 3, 2};
  return kBits.at(Level(ecc));
}

}
