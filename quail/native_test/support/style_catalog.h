/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_NATIVE_TEST_STYLE_CATALOG_H_
#define QUAIL_NATIVE_TEST_STYLE_CATALOG_H_

#include <string>
#include <vector>

#include "geometry/style.h"

namespace quail::test {

/// A named geometry style used by tests, goldens and render checks.
struct NamedStyle {
  std::string name;
  geometry::GeometryOptions options;
};

/// Every module shape with every eye shape, plus silhouettes and quiet zones.
std::vector<NamedStyle> StyleCatalog();

/// Every outline of ADR 0021 with square modules and eyes: the built-ins,
/// both fits, outer padding, the preset outlines and seeded random ones.
std::vector<NamedStyle> SilhouetteCatalog();

}

#endif
