/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ENCODER_SYMBOL_MATRIX_H_
#define QUAIL_ENCODER_SYMBOL_MATRIX_H_

#include <cstdint>
#include <span>
#include <vector>

#include "types.h"

namespace quail::encoder {

/// A symbol under construction: module colours plus a mask of function
/// modules (finders, separators, timing, alignment, format, version, dark).
class Matrix {
 public:
  explicit Matrix(int version);

  [[nodiscard]] int size() const { return size_; }
  [[nodiscard]] int version() const { return version_; }
  [[nodiscard]] bool dark(int x, int y) const;
  [[nodiscard]] bool function(int x, int y) const;
  [[nodiscard]] const std::vector<uint8_t>& modules() const { return dark_; }

  /// Places interleaved codewords in the ISO/IEC 18004 zigzag order.
  void PlaceCodewords(std::span<const uint8_t> codewords);

  /// XORs every non-function module with mask pattern `mask` (0 to 7).
  void ApplyMask(int mask);

  /// Draws both copies of the format information for `ecc` and `mask`.
  void DrawFormat(EccLevel ecc, int mask);

 private:
  void Set(int x, int y, bool dark);
  void SetFunction(int x, int y, bool dark);
  void DrawFunctionPatterns();
  void DrawFinder(int cx, int cy);
  void DrawAlignment(int cx, int cy);
  void DrawVersion();
  [[nodiscard]] std::size_t Index(int x, int y) const;

  int version_;
  int size_;
  std::vector<uint8_t> dark_;
  std::vector<uint8_t> function_;
};

/// The 15-bit format information word for `ecc` and `mask`, masked with
/// 0x5412 (ISO/IEC 18004:2015 section 7.9).
uint32_t FormatWord(EccLevel ecc, int mask);

/// The 18-bit version information word for `version` 7 to 40 (section
/// 7.10).
uint32_t VersionWord(int version);

/// True when mask pattern `mask` inverts the module in row `y`, column `x`
/// (ISO/IEC 18004:2015 Table 10).
bool MaskInverts(int mask, int x, int y);

}

#endif
