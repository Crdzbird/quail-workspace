/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ROLES_ROLES_H_
#define QUAIL_ROLES_ROLES_H_

#include <cstdint>
#include <vector>

namespace quail::roles {

/// What a module of a symbol is for (ISO/IEC 18004:2015 section 6.3).
enum class Role : uint8_t {
  kData = 0,
  kFinderFrame = 1,
  kFinderBall = 2,
  kSeparator = 3,
  kTiming = 4,
  kAlignmentFrame = 5,
  kAlignmentBall = 6,
  kFormat = 7,
  kVersion = 8,
  kDarkModule = 9,
};

/// Role of one module. `group` is the finder index (0 top left, 1 top
/// right, 2 bottom left) or the alignment pattern index, else 0. For data
/// modules `codeword` is the index in the interleaved codeword stream and
/// `bit` the bit within it (7 is the most significant); remainder modules
/// have `codeword` -1.
struct ModuleInfo {
  Role role = Role::kData;
  uint8_t group = 0;
  uint8_t bit = 0;
  int16_t codeword = -1;
};

/// Roles of every module of a symbol of `version`, row-major.
std::vector<ModuleInfo> Classify(int version);

/// True for roles drawn as part of a function pattern rather than data.
bool IsFunction(Role role);

}

#endif
