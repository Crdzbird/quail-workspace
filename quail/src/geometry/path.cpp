/* SPDX-License-Identifier: Apache-2.0 */
#include "geometry/path.h"

#include <utility>

namespace quail::geometry {

void Path::Reserve(std::size_t subpaths, std::size_t verbs,
                   std::size_t points) {
  groups_.reserve(groups_.size() + subpaths);
  verbs_.reserve(verbs_.size() + (subpaths * verbs));
  points_.reserve(points_.size() + (2 * subpaths * points));
}

void Path::MoveTo(int32_t x, int32_t y, uint16_t group) {
  verbs_.push_back(static_cast<uint8_t>(Verb::kMove));
  points_.insert(points_.end(), {x, y});
  groups_.push_back(group);
  x_ = start_x_ = x;
  y_ = start_y_ = y;
}

void Path::LineTo(int32_t x, int32_t y) {
  if (x == x_ && y == y_) {
    return;
  }
  x_ = x;
  y_ = y;
  verbs_.push_back(static_cast<uint8_t>(Verb::kLine));
  points_.insert(points_.end(), {x, y});
}

void Path::CubicTo(int32_t x1, int32_t y1, int32_t x2, int32_t y2, int32_t x3,
                   int32_t y3) {
  verbs_.push_back(static_cast<uint8_t>(Verb::kCubic));
  points_.insert(points_.end(), {x1, y1, x2, y2, x3, y3});
  x_ = x3;
  y_ = y3;
}

void Path::Close() {
  verbs_.push_back(static_cast<uint8_t>(Verb::kClose));
  x_ = start_x_;
  y_ = start_y_;
}

Path Path::FromParts(std::vector<uint8_t> verbs, std::vector<int32_t> points,
                     std::vector<uint16_t> groups) {
  Path path;
  path.verbs_ = std::move(verbs);
  path.points_ = std::move(points);
  path.groups_ = std::move(groups);
  return path;
}

}
