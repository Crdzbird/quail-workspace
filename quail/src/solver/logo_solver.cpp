/* SPDX-License-Identifier: Apache-2.0 */
#include "solver/logo_solver.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <vector>

#include "encoder/cell_index.h"
#include "encoder/tables.h"
#include "roles/roles.h"
#include "solver/blocks.h"

namespace quail::solver {
namespace {

constexpr int64_t kUnit = 1024;

struct Box {
  int64_t x0, y0, x1, y1;
};

struct Excavation {
  Box inner;
  int64_t radius;
};

Excavation Shape(const LogoRequest& r) {
  const int64_t w = r.width;
  const int64_t h = r.height;
  const int64_t p = r.padding;
  if (r.shape == LogoShape::kCircle) {
    const int64_t radius = (std::min(w, h) / 2) + p;
    return {
        .inner =
            {
                .x0 = r.center_x,
                .y0 = r.center_y,
                .x1 = r.center_x,
                .y1 = r.center_y,
            },
        .radius = radius,
    };
  }
  const int64_t corner =
      r.shape == LogoShape::kRoundedRect
          ? std::clamp<int64_t>(r.corner_radius, 0, std::min(w, h) / 2) + p
          : 0;
  const int64_t half_w = (w / 2) + p;
  const int64_t half_h = (h / 2) + p;
  return {
      .inner =
          {
              .x0 = r.center_x - half_w + corner,
              .y0 = r.center_y - half_h + corner,
              .x1 = r.center_x + half_w - corner,
              .y1 = r.center_y + half_h - corner,
          },
      .radius = corner,
  };
}

bool Overlaps(const Excavation& e, int64_t x, int64_t y) {
  const Box cell{
      .x0 = x * kUnit,
      .y0 = y * kUnit,
      .x1 = (x + 1) * kUnit,
      .y1 = (y + 1) * kUnit,
  };
  const bool strict = cell.x0 < e.inner.x1 && cell.x1 > e.inner.x0 &&
                      cell.y0 < e.inner.y1 && cell.y1 > e.inner.y0;
  const auto dx =
      std::max<int64_t>({0, cell.x0 - e.inner.x1, e.inner.x0 - cell.x1});
  const auto dy =
      std::max<int64_t>({0, cell.y0 - e.inner.y1, e.inner.y0 - cell.y1});
  return strict || (dx * dx) + (dy * dy) < e.radius * e.radius;
}

bool InsideShape(const LogoRequest& r, int64_t x, int64_t y) {
  const int64_t half_w = r.width / 2;
  const int64_t half_h = r.height / 2;
  const int64_t dx = x - r.center_x;
  const int64_t dy = y - r.center_y;
  if (r.shape == LogoShape::kCircle) {
    const int64_t radius = std::min(half_w, half_h);
    return (dx * dx) + (dy * dy) <= radius * radius;
  }
  if (std::abs(dx) > half_w || std::abs(dy) > half_h) {
    return false;
  }
  if (r.shape == LogoShape::kRect) {
    return true;
  }
  const int64_t corner =
      std::clamp<int64_t>(r.corner_radius, 0, std::min(half_w, half_h));
  const int64_t ex = std::max<int64_t>(0, std::abs(dx) - (half_w - corner));
  const int64_t ey = std::max<int64_t>(0, std::abs(dy) - (half_h - corner));
  return (ex * ex) + (ey * ey) <= corner * corner;
}

int64_t Gap(int64_t a0, int64_t a1, int64_t b0, int64_t b1) {
  return std::max<int64_t>({0, b0 - a1, a0 - b1});
}

/// Marks every module within `padding` of a visible artwork cell whose
/// centre lies inside the logo's shape.
std::vector<uint8_t> ArtworkCells(const LogoRequest& r, int size) {
  std::vector<uint8_t> near(
      static_cast<std::size_t>(size) * static_cast<std::size_t>(size), 0);
  const int64_t w = r.artwork_width;
  const int64_t h = r.artwork_height;
  const int64_t left = r.center_x - (r.width / 2);
  const int64_t top = r.center_y - (r.height / 2);
  const int64_t p = r.padding;
  for (int64_t j = 0; j < h; ++j) {
    for (int64_t i = 0; i < w; ++i) {
      if (r.artwork[static_cast<std::size_t>((j * w) + i)] == 0) {
        continue;
      }
      const int64_t x0 = left + ((i * r.width) / w);
      const int64_t x1 = left + (((i + 1) * r.width) / w);
      const int64_t y0 = top + ((j * r.height) / h);
      const int64_t y1 = top + (((j + 1) * r.height) / h);
      if (!InsideShape(r, (x0 + x1) / 2, (y0 + y1) / 2)) {
        continue;
      }
      const int64_t mx0 = std::max<int64_t>(0, (x0 - p) / kUnit);
      const int64_t mx1 = std::min<int64_t>(size - 1, (x1 + p) / kUnit);
      const int64_t my0 = std::max<int64_t>(0, (y0 - p) / kUnit);
      const int64_t my1 = std::min<int64_t>(size - 1, (y1 + p) / kUnit);
      for (int64_t my = my0; my <= my1; ++my) {
        for (int64_t mx = mx0; mx <= mx1; ++mx) {
          const int64_t dx = Gap(x0, x1, mx * kUnit, (mx + 1) * kUnit);
          const int64_t dy = Gap(y0, y1, my * kUnit, (my + 1) * kUnit);
          const bool overlap = dx == 0 && dy == 0 && x1 > mx * kUnit &&
                               x0 < (mx + 1) * kUnit && y1 > my * kUnit &&
                               y0 < (my + 1) * kUnit;
          if (overlap || (dx * dx) + (dy * dy) < p * p) {
            near[CellIndex(static_cast<int>(mx), static_cast<int>(my), size)] =
                1;
          }
        }
      }
    }
  }
  return near;
}

bool Within(const Excavation& e, int64_t side) {
  return e.inner.x0 - e.radius >= 0 && e.inner.y0 - e.radius >= 0 &&
         e.inner.x1 + e.radius <= side && e.inner.y1 + e.radius <= side;
}

struct Context {
  int version;
  encoder::EccLevel ecc;
  int size;
  std::vector<roles::ModuleInfo> info;
  std::vector<int16_t> blocks;
  int allowed;
  int block_count;
};

LogoSolution Evaluate(const Context& c, const LogoRequest& request) {
  LogoSolution out;
  out.allowed = c.allowed;
  const Excavation e = Shape(request);
  if (!Within(e, static_cast<int64_t>(c.size) * kUnit)) {
    out.verdict = LogoVerdict::kTouchesFunctionPatterns;
    return out;
  }
  out.excavated.assign(c.info.size(), 0);
  std::vector<uint8_t> touched(c.blocks.size(), 0);
  const std::vector<uint8_t> art = request.artwork == nullptr
                                       ? std::vector<uint8_t>{}
                                       : ArtworkCells(request, c.size);
  for (int y = 0; y < c.size; ++y) {
    for (int x = 0; x < c.size; ++x) {
      const std::size_t i = CellIndex(x, y, c.size);
      if (art.empty() ? !Overlaps(e, x, y) : art[i] == 0) {
        continue;
      }
      const roles::Role role = c.info[i].role;
      const bool alignment = role == roles::Role::kAlignmentFrame ||
                             role == roles::Role::kAlignmentBall;
      if (alignment && request.keep_alignment) {
        ++out.kept_alignment;
        continue;
      }
      if (roles::IsFunction(role)) {
        out.excavated[i] = 1;
        out.verdict = LogoVerdict::kTouchesFunctionPatterns;
        return out;
      }
      out.excavated[i] = 1;
      if (c.info[i].codeword >= 0) {
        touched[static_cast<std::size_t>(c.info[i].codeword)] = 1;
      }
    }
  }
  std::vector<int32_t> per_block(static_cast<std::size_t>(c.block_count), 0);
  for (std::size_t cw = 0; cw < touched.size(); ++cw) {
    per_block[static_cast<std::size_t>(c.blocks[cw])] += touched[cw];
  }
  out.worst_affected = *std::ranges::max_element(per_block);
  out.verdict = out.worst_affected <= c.allowed ? LogoVerdict::kFits
                                                : LogoVerdict::kExceedsBudget;
  return out;
}

bool Valid(int version, encoder::EccLevel ecc, const LogoRequest& r) {
  return version >= 1 && version <= 40 && static_cast<int>(ecc) <= 3 &&
         r.width > 0 && r.height > 0 && r.padding >= 0 &&
         r.corner_radius >= 0 && r.budget_numerator >= 0 &&
         r.budget_denominator > 0 &&
         r.budget_numerator <= r.budget_denominator &&
         static_cast<int>(r.shape) <= 2 && r.width <= 177 * kUnit &&
         r.height <= 177 * kUnit && r.padding <= 177 * kUnit &&
         (r.artwork == nullptr
              ? r.artwork_width == 0 && r.artwork_height == 0
              : r.artwork_width >= 1 && r.artwork_width <= 512 &&
                    r.artwork_height >= 1 && r.artwork_height <= 512);
}

LogoRequest Scaled(const LogoRequest& r, int64_t width) {
  LogoRequest out = r;
  out.width = static_cast<int32_t>(width);
  out.height = static_cast<int32_t>((width * r.height) / r.width);
  out.corner_radius = static_cast<int32_t>((width * r.corner_radius) / r.width);
  return out;
}

}

LogoSolution SolveLogo(int version, encoder::EccLevel ecc,
                       const LogoRequest& request) {
  if (!Valid(version, ecc, request)) {
    return {};
  }
  const Context c{
      .version = version,
      .ecc = ecc,
      .size = encoder::SymbolSize(version),
      .info = roles::Classify(version),
      .blocks = CodewordBlocks(version, ecc),
      .allowed =
          static_cast<int>((static_cast<int64_t>(BlockCapacity(version, ecc)) *
                            request.budget_numerator) /
                           request.budget_denominator),
      .block_count = encoder::NumBlocks(ecc, version),
  };
  LogoSolution out = Evaluate(c, request);
  int64_t low = 0;
  int64_t high = static_cast<int64_t>(c.size) * kUnit;
  while (low < high) {
    const int64_t mid = (low + high + 1) / 2;
    const LogoRequest candidate = Scaled(request, mid);
    const bool fits = candidate.height > 0 &&
                      Evaluate(c, candidate).verdict == LogoVerdict::kFits;
    low = fits ? mid : low;
    high = fits ? high : mid - 1;
  }
  const LogoRequest best = Scaled(request, low);
  out.max_width = best.width;
  out.max_height = best.height;
  return out;
}

}
