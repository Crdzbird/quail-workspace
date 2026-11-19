/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_READER_FINDER_DETECTOR_H_
#define QUAIL_READER_FINDER_DETECTOR_H_

#include <vector>

#include "reader/components.h"

namespace quail::reader {

/// A ring-with-ball pattern: its centre and the ring's mean side.
struct NestedPattern {
  double x = 0;
  double y = 0;
  double side = 0;
};

/// Shape-agnostic nested patterns (ADR 0018): a dark ring component whose
/// centroid sits at its box centre, enclosing a dark component at the same
/// centre whose side is between `low` and `high` times the ring's (3/7 for
/// finder patterns, 1/5 for alignment patterns). Square, rounded, circle
/// and diamond eyes all qualify.
std::vector<NestedPattern> FindNested(const std::vector<Component>& parts,
                                      double low, double high);

}

#endif
