/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ENCODER_CELL_INDEX_H_
#define QUAIL_ENCODER_CELL_INDEX_H_

#include <cstddef>
#include <cstdint>

namespace quail {

/// The index of column `x` in row `y` of a row-major grid `width` cells
/// wide: modules of a symbol, cells of a canvas or pixels of an image. The
/// caller keeps x and y inside the grid.
constexpr std::size_t CellIndex(int32_t x, int32_t y, int32_t width) {
  return (static_cast<std::size_t>(y) * static_cast<std::size_t>(width)) +
         static_cast<std::size_t>(x);
}

/// Cells in a square grid of `side` by `side`.
constexpr std::size_t CellCount(int32_t side) {
  return static_cast<std::size_t>(side) * static_cast<std::size_t>(side);
}

}

#endif
