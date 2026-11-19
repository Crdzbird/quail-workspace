/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_GEOMETRY_EYES_H_
#define QUAIL_GEOMETRY_EYES_H_

#include <cstdint>

#include "geometry/path.h"
#include "geometry/style.h"

namespace quail::geometry {

/// Adds a square frame `side` modules wide, one module thick, with its top
/// left corner at (x, y) units.
void AddFrame(Path& path, int32_t x, int32_t y, int32_t side,
              const EyeStyle& style, int group);

/// Adds a ball `side` modules wide with its top left corner at (x, y) units.
void AddBall(Path& path, int32_t x, int32_t y, int32_t side,
             const EyeStyle& style, int group);

}

#endif
