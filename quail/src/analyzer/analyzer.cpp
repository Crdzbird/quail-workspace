/* SPDX-License-Identifier: Apache-2.0 */
#include "analyzer/analyzer.h"

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <vector>

#include "analyzer/patterns.h"
#include "raster/rasterizer.h"
#include "roles/roles.h"
#include "solver/blocks.h"

namespace quail::analyzer {
namespace {

using roles::Role;

constexpr int32_t kPpm = kAnalysisPixels;
constexpr int32_t kIsoQuietZone = 4;
constexpr int32_t kBlurRadius = kPpm / 4;
constexpr int32_t kBlock = 2 * kPpm;

/// Where the symbol sits on a rasterized canvas.
struct Frame {
  const raster::Raster* image = nullptr;
  const raster::Raster* mask = nullptr;
  int32_t offset_x = 0;
  int32_t offset_y = 0;
  int32_t size = 0;
};

std::size_t Index(int32_t x, int32_t y, int32_t width) {
  return (static_cast<std::size_t>(y) * static_cast<std::size_t>(width)) +
         static_cast<std::size_t>(x);
}

std::size_t Slot(Check check) { return static_cast<std::size_t>(check); }

/// Sum of the `2 * radius + 1` pixels around `i` on one line; pixels
/// outside read light.
int32_t BoxSum(const raster::Raster& in, int32_t line, int32_t i,
               int32_t radius, bool across) {
  const int32_t length = across ? in.width : in.height;
  int32_t sum = 0;
  for (int32_t k = i - radius; k <= i + radius; ++k) {
    const bool inside = k >= 0 && k < length;
    sum += inside ? in.gray[across ? Index(k, line, in.width)
                                   : Index(line, k, in.width)]
                  : 255;
  }
  return sum;
}

/// Box blur of radius `radius` along one axis.
raster::Raster BlurAxis(const raster::Raster& in, int32_t radius, bool across) {
  raster::Raster out = in;
  const int32_t lines = across ? in.height : in.width;
  const int32_t length = across ? in.width : in.height;
  const int32_t taps = (2 * radius) + 1;
  for (int32_t line = 0; line < lines; ++line) {
    for (int32_t i = 0; i < length; ++i) {
      const int32_t sum = BoxSum(in, line, i, radius, across);
      out.gray[across ? Index(i, line, in.width) : Index(line, i, in.width)] =
          static_cast<uint8_t>((sum + (taps / 2)) / taps);
    }
  }
  return out;
}

/// The mean of each block of kBlock pixels averaged over the 5 x 5 blocks
/// around it.
std::vector<int32_t> BlockThresholds(const raster::Raster& in, int32_t bw,
                                     int32_t bh) {
  std::vector<int64_t> sums(Index(0, bh, bw));
  std::vector<int64_t> counts(sums.size());
  for (int32_t y = 0; y < in.height; ++y) {
    for (int32_t x = 0; x < in.width; ++x) {
      const std::size_t b = Index(x / kBlock, y / kBlock, bw);
      sums[b] += in.gray[Index(x, y, in.width)];
      ++counts[b];
    }
  }
  std::vector<int32_t> threshold(sums.size());
  for (int32_t by = 0; by < bh; ++by) {
    for (int32_t bx = 0; bx < bw; ++bx) {
      int64_t sum = 0;
      int64_t count = 0;
      for (int32_t y = std::max(0, by - 2); y <= std::min(bh - 1, by + 2);
           ++y) {
        for (int32_t x = std::max(0, bx - 2); x <= std::min(bw - 1, bx + 2);
             ++x) {
          sum += sums[Index(x, y, bw)];
          count += counts[Index(x, y, bw)];
        }
      }
      threshold[Index(bx, by, bw)] = static_cast<int32_t>(sum / count);
    }
  }
  return threshold;
}

/// Binarizes `in` against the local mean, as zxing-cpp's HybridBinarizer
/// does.
raster::Raster Binarize(const raster::Raster& in) {
  const int32_t bw = (in.width + kBlock - 1) / kBlock;
  const int32_t bh = (in.height + kBlock - 1) / kBlock;
  const std::vector<int32_t> threshold = BlockThresholds(in, bw, bh);
  raster::Raster out = in;
  for (int32_t y = 0; y < in.height; ++y) {
    for (int32_t x = 0; x < in.width; ++x) {
      const std::size_t i = Index(x, y, in.width);
      const int32_t gray = in.gray[i];
      out.gray[i] =
          gray < threshold[Index(x / kBlock, y / kBlock, bw)] ? 0 : 255;
    }
  }
  return out;
}

int32_t Coverage(const raster::Raster& image, int32_t x0, int32_t y0,
                 int32_t side) {
  int64_t dark = 0;
  for (int32_t y = y0; y < y0 + side; ++y) {
    for (int32_t x = x0; x < x0 + side; ++x) {
      dark += 255 - image.gray[Index(x, y, image.width)];
    }
  }
  return static_cast<int32_t>((dark * 1000) / (int64_t{side} * side * 255));
}

int32_t CenterX(const Frame& f, int32_t module) {
  return ((f.offset_x + module) * kPpm) + (kPpm / 2);
}

int32_t CenterY(const Frame& f, int32_t module) {
  return ((f.offset_y + module) * kPpm) + (kPpm / 2);
}

/// Whether the centre of module (x, y) reads the other colour.
bool Wrong(const encoder::QrCode& code, const Frame& f, int32_t x, int32_t y) {
  const int32_t px = ((f.offset_x + x) * kPpm) + (kPpm / 4);
  const int32_t py = ((f.offset_y + y) * kPpm) + (kPpm / 4);
  const bool reads_dark = Coverage(*f.image, px, py, kPpm / 2) > 500;
  return (code.modules[Index(x, y, code.size)] != 0) != reads_dark;
}

/// The worst block's erroneous codewords in permille of its capacity.
int32_t BlockLoad(const encoder::QrCode& code, const std::vector<uint8_t>& bad,
                  const std::vector<int16_t>& blocks) {
  std::vector<int32_t> per_block;
  for (std::size_t c = 0; c < blocks.size(); ++c) {
    const auto b = static_cast<std::size_t>(blocks[c]);
    per_block.resize(std::max(per_block.size(), b + 1), 0);
    per_block[b] += bad[c];
  }
  const int32_t worst = per_block.empty() ? 0 : std::ranges::max(per_block);
  return (worst * 1000) / solver::BlockCapacity(code.version, code.ecc);
}

/// What one pass learns from the modules.
struct Tally {
  std::vector<uint8_t> bad;
  std::array<std::array<int32_t, 2>, 2> copies{};
  int32_t wrong = 0;
  int32_t hidden = 0;
};

void Count(const roles::ModuleInfo& m, bool wrong, bool gone, Tally& t) {
  if (m.role == Role::kFormat || m.role == Role::kVersion) {
    t.copies.at(m.role == Role::kFormat ? 0 : 1).at(m.group) += wrong ? 1 : 0;
  }
  if (m.role != Role::kData) {
    return;
  }
  t.hidden += gone ? 1 : 0;
  t.wrong += wrong && !gone ? 1 : 0;
  if (m.codeword >= 0 && (wrong || gone)) {
    t.bad.at(static_cast<std::size_t>(m.codeword)) = 1;
  }
}

void MeasureModules(const encoder::QrCode& code,
                    std::span<const uint8_t> hidden, const Frame& f,
                    Measurements& out) {
  const auto info = roles::Classify(code.version);
  const auto blocks = solver::CodewordBlocks(code.version, code.ecc);
  Tally t;
  t.bad.assign(blocks.size(), 0);
  for (int32_t y = 0; y < code.size; ++y) {
    for (int32_t x = 0; x < code.size; ++x) {
      const std::size_t i = Index(x, y, code.size);
      const bool gone = !hidden.empty() && hidden[i] != 0;
      Count(info[i], Wrong(code, f, x, y), gone, t);
    }
  }
  out.hidden_modules = t.hidden;
  out.wrong_modules = t.wrong;
  out.values.at(Slot(Check::kCodewords)) = BlockLoad(code, t.bad, blocks);
  out.values.at(Slot(Check::kFormat)) =
      std::max(std::min(t.copies[0][0], t.copies[0][1]),
               std::min(t.copies[1][0], t.copies[1][1]));
}

int32_t MeasureInk(const encoder::QrCode& code, std::span<const uint8_t> hidden,
                   const Frame& f) {
  const auto info = roles::Classify(code.version);
  int64_t ink = 0;
  int64_t inked = 0;
  for (int32_t y = 0; y < code.size; ++y) {
    for (int32_t x = 0; x < code.size; ++x) {
      const std::size_t i = Index(x, y, code.size);
      if (info[i].role != Role::kData || code.modules[i] == 0 ||
          (!hidden.empty() && hidden[i] != 0)) {
        continue;
      }
      ink += Coverage(*f.image, (f.offset_x + x) * kPpm,
                      (f.offset_y + y) * kPpm, kPpm);
      ++inked;
    }
  }
  return inked == 0 ? 1000 : static_cast<int32_t>(ink / inked);
}

int32_t MeasureFinders(const Frame& f) {
  const int32_t far = f.size - 4;
  using Pair = std::array<int32_t, 2>;
  const std::array<Pair, 3> centres = {
      Pair{3, 3},
      Pair{far, 3},
      Pair{3, far},
  };
  constexpr std::array<Pair, 4> kLines = {
      Pair{1, 0},
      Pair{0, 1},
      Pair{1, 1},
      Pair{1, -1},
  };
  int32_t worst = 0;
  for (const auto& c : centres) {
    for (const auto& d : kLines) {
      worst = std::max(worst, FinderDeviation(*f.image, CenterX(f, c[0]),
                                              CenterY(f, c[1]), d[0], d[1]));
    }
  }
  return worst;
}

int32_t MeasureTiming(const Frame& f) {
  const int32_t length = (f.size - 16) * kPpm;
  const int32_t dark = (f.size - 15) / 2;
  return std::max(
      TimingDeviation(*f.image, (f.offset_x + 8) * kPpm, CenterY(f, 6), 1, 0,
                      length, kPpm, dark),
      TimingDeviation(*f.image, CenterX(f, 6), (f.offset_y + 8) * kPpm, 0, 1,
                      length, kPpm, dark));
}

int32_t MeasureAlignment(const encoder::QrCode& code, const Frame& f) {
  const auto info = roles::Classify(code.version);
  int32_t worst = 0;
  for (int32_t y = 0; y < code.size; ++y) {
    for (int32_t x = 0; x < code.size; ++x) {
      if (info[Index(x, y, code.size)].role != Role::kAlignmentBall) {
        continue;
      }
      const int32_t cx = CenterX(f, x);
      const int32_t cy = CenterY(f, y);
      worst = std::max({
          worst,
          AlignmentDeviation(*f.image, cx, cy, 1, 0),
          AlignmentDeviation(*f.image, cx, cy, 0, 1),
      });
    }
  }
  return worst;
}

bool Bad(const Frame& f, int32_t x, int32_t y) {
  if (x < 0 || y < 0 || x >= f.image->width || y >= f.image->height) {
    return true;
  }
  const std::size_t i = Index(x, y, f.image->width);
  return f.image->gray[i] < kDarkBelow ||
         (!f.mask->gray.empty() && f.mask->gray[i] >= kDarkBelow);
}

/// The symbol's pixel box: [x0, x1) by [y0, y1).
struct Box {
  int32_t x0 = 0;
  int32_t x1 = 0;
  int32_t y0 = 0;
  int32_t y1 = 0;
};

/// Chebyshev distance in pixels from (x, y) to the nearest finder pattern
/// of the symbol in box `b`.
int32_t FinderDistance(int32_t x, int32_t y, const Box& b) {
  const int32_t eye = 7 * kPpm;
  const std::array<std::array<int32_t, 2>, 3> corners = {
      {{b.x0, b.y0}, {b.x1 - eye, b.y0}, {b.x0, b.y1 - eye}},
  };
  int32_t best = b.x1 - b.x0;
  for (const auto& c : corners) {
    best = std::min(best, std::max({
                              c[0] - x,
                              x - (c[0] + eye - 1),
                              c[1] - y,
                              y - (c[1] + eye - 1),
                              0,
                          }));
  }
  return best;
}

/// The light margin outside the symbol around its three finder patterns,
/// in permille of a module up to four modules. Readers find a symbol by
/// its finders, so this is the margin that counts; for codes whose quiet
/// zone is free of decoration it equals the margin around the symbol.
int32_t MeasureQuietZone(const Frame& f) {
  const int32_t limit = kIsoQuietZone * kPpm;
  const Box b{
      .x0 = f.offset_x * kPpm,
      .x1 = (f.offset_x + f.size) * kPpm,
      .y0 = f.offset_y * kPpm,
      .y1 = (f.offset_y + f.size) * kPpm,
  };
  int32_t margin = limit;
  for (int32_t y = b.y0 - limit; y < b.y1 + limit; ++y) {
    for (int32_t x = b.x0 - limit; x < b.x1 + limit; ++x) {
      const int32_t outside =
          std::max({b.x0 - x, x - b.x1 + 1, b.y0 - y, y - b.y1 + 1});
      const int32_t d = FinderDistance(x, y, b);
      if (outside > 0 && d - 1 < margin && Bad(f, x, y)) {
        margin = d - 1;
      }
    }
  }
  return (margin * 1000) / kPpm;
}

bool Fits(const encoder::QrCode& code, std::span<const uint8_t> hidden,
          const geometry::Geometry& geometry) {
  const std::size_t cells = Index(0, code.size, code.size);
  const int32_t side = geometry.width / geometry::kUnit;
  return code.version >= encoder::kMinVersion &&
         code.version <= encoder::kMaxVersion &&
         code.size == (4 * code.version) + 17 && code.modules.size() == cells &&
         (hidden.empty() || hidden.size() == cells) &&
         geometry.width == geometry.height && geometry.width > 0 &&
         geometry.width % geometry::kUnit == 0 && side >= code.size &&
         (geometry.symbol_x >= 0 ? geometry.symbol_x + code.size <= side &&
                                       geometry.symbol_y + code.size <= side
                                 : (side - code.size) % 2 == 0);
}

raster::Raster OutlineMask(const geometry::Geometry& geometry) {
  if (geometry.outline.empty()) {
    return {};
  }
  const geometry::Geometry outline{
      .width = geometry.width,
      .height = geometry.height,
      .layers =
          {
              geometry::Layer{
                  .role = geometry::LayerRole::kData,
                  .path = geometry.outline,
              },
          },
      .outline = {},
  };
  return raster::Rasterize(outline, kPpm);
}

void MeasurePass(const encoder::QrCode& code, std::span<const uint8_t> hidden,
                 const Frame& f, Measurements& out) {
  Measurements m;
  MeasureModules(code, hidden, f, m);
  m.values.at(Slot(Check::kFinders)) = MeasureFinders(f);
  m.values.at(Slot(Check::kTiming)) = MeasureTiming(f);
  m.values.at(Slot(Check::kAlignment)) = MeasureAlignment(code, f);
  for (std::size_t i = 0; i < m.values.size(); ++i) {
    out.values.at(i) = std::max(out.values.at(i), m.values.at(i));
  }
  out.wrong_modules = std::max(out.wrong_modules, m.wrong_modules);
  out.hidden_modules = m.hidden_modules;
}

}

bool Measure(const encoder::QrCode& code, std::span<const uint8_t> hidden,
             const geometry::Geometry& geometry, Measurements& out) {
  if (!Fits(code, hidden, geometry)) {
    return false;
  }
  const raster::Raster image = raster::Rasterize(geometry, kPpm);
  if (image.gray.empty()) {
    return false;
  }
  const raster::Raster mask = OutlineMask(geometry);
  const int32_t centred = ((geometry.width / geometry::kUnit) - code.size) / 2;
  const int32_t offset_x = geometry.symbol_x >= 0 ? geometry.symbol_x : centred;
  const int32_t offset_y = geometry.symbol_y >= 0 ? geometry.symbol_y : centred;
  const raster::Raster sharp = Binarize(image);
  const raster::Raster soft = Binarize(
      BlurAxis(BlurAxis(image, kBlurRadius, true), kBlurRadius, false));
  out = {};
  for (const raster::Raster* pass : {&sharp, &soft}) {
    MeasurePass(code, hidden,
                Frame{
                    .image = pass,
                    .mask = &mask,
                    .offset_x = offset_x,
                    .offset_y = offset_y,
                    .size = code.size,
                },
                out);
  }
  const Frame drawn{
      .image = &image,
      .mask = &mask,
      .offset_x = offset_x,
      .offset_y = offset_y,
      .size = code.size,
  };
  out.values.at(Slot(Check::kInk)) = MeasureInk(code, hidden, drawn);
  const int32_t quiet = MeasureQuietZone(drawn);
  out.values.at(Slot(Check::kQuietZone)) = quiet;
  out.flags |= quiet < kIsoQuietZone * 1000 ? kFlagQuietZoneBelowIso : 0U;
  out.flags |= out.hidden_modules > 0 ? kFlagHiddenModules : 0U;
  out.flags |= geometry.outline.empty() ? 0U : kFlagOutline;
  return true;
}

}
