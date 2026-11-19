/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_READER_HOMOGRAPHY_H_
#define QUAIL_READER_HOMOGRAPHY_H_

#include <array>

namespace quail::reader {

/// A 3 x 3 projective transform, row-major, h[8] normalised to 1.
struct Homography {
  std::array<double, 9> h{1, 0, 0, 0, 1, 0, 0, 0, 1};
};

/// Maps (x, y) through `t` into (ox, oy); false when the point maps to
/// infinity.
bool MapPoint(const Homography& t, double x, double y, double& ox, double& oy);

/// The transform taking the four `from` points onto the four `to` points
/// (x0, y0, x1, y1, ...), or false when they are degenerate.
bool SolveHomography(const std::array<double, 8>& from,
                     const std::array<double, 8>& to, Homography& out);

}

#endif
