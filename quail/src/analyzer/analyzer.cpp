/* SPDX-License-Identifier: Apache-2.0 */
#include "analyzer/analyzer.h"

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <vector>

#include "analyzer/filters.h"
#include "analyzer/patterns.h"
#include "raster/rasterizer.h"
#include "roles/roles.h"
#include "solver/blocks.h"

namespace quail::analyzer {
namespace {

using roles::Role;

constexpr int32_t kPpm = kAnalysisPixels;
constexpr int32_t kIsoQuietZone = 4;

/// The symbol being measured.
struct Subject {
  const encoder::QrCode* code = nullptr;
  std::span<const uint8_t> hidden;
  std::vector<roles::ModuleInfo> info;
};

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

void MeasureModules(const Subject& subject, const Frame& f, Measurements& out) {
  const encoder::QrCode& code = *subject.code;
  const auto blocks = solver::CodewordBlocks(code.version, code.ecc);
  Tally t;
  t.bad.assign(blocks.size(), 0);
  for (int32_t y = 0; y < code.size; ++y) {
    for (int32_t x = 0; x < code.size; ++x) {
      const std::size_t i = Index(x, y, code.size);
      const bool gone = !subject.hidden.empty() && subject.hidden[i] != 0;
      Count(subject.info[i], Wrong(code, f, x, y), gone, t);
    }
  }
  out.hidden_modules = t.hidden;
  out.wrong_modules = t.wrong;
  out.values.at(Slot(Check::kCodewords)) = BlockLoad(code, t.bad, blocks);
  out.values.at(Slot(Check::kFormat)) =
      std::max(std::min(t.copies[0][0], t.copies[0][1]),
               std::min(t.copies[1][0], t.copies[1][1]));
}

int32_t MeasureInk(const Subject& subject, const Frame& f) {
  const encoder::QrCode& code = *subject.code;
  int64_t ink = 0;
  int64_t inked = 0;
  for (int32_t y = 0; y < code.size; ++y) {
    for (int32_t x = 0; x < code.size; ++x) {
      const std::size_t i = Index(x, y, code.size);
      if (subject.info[i].role != Role::kData || code.modules[i] == 0 ||
          (!subject.hidden.empty() && subject.hidden[i] != 0)) {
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

int32_t MeasureAlignment(const Subject& subject, const Frame& f) {
  int32_t worst = 0;
  for (int32_t y = 0; y < f.size; ++y) {
    for (int32_t x = 0; x < f.size; ++x) {
      if (subject.info[Index(x, y, f.size)].role != Role::kAlignmentBall) {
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

/// The light margin around the finder pattern at module (mx, my), in
/// pixels, as far as it lies outside the symbol and at most `limit`.
int32_t FinderMargin(const Frame& f, int32_t mx, int32_t my, int32_t limit) {
  const int32_t symbol_x = f.offset_x * kPpm;
  const int32_t symbol_y = f.offset_y * kPpm;
  const int32_t symbol = f.size * kPpm;
  const int32_t x0 = symbol_x + (mx * kPpm);
  const int32_t y0 = symbol_y + (my * kPpm);
  const int32_t last = (7 * kPpm) - 1;
  int32_t margin = limit;
  for (int32_t y = y0 - limit; y <= y0 + last + limit; ++y) {
    for (int32_t x = x0 - limit; x <= x0 + last + limit; ++x) {
      const bool inside = x >= symbol_x && x < symbol_x + symbol &&
                          y >= symbol_y && y < symbol_y + symbol;
      const int32_t distance =
          std::max({x0 - x, x - x0 - last, y0 - y, y - y0 - last});
      if (!inside && distance <= margin && Bad(f, x, y)) {
        margin = distance - 1;
      }
    }
  }
  return margin;
}

/// The light margin outside the symbol around its three finder patterns,
/// in permille of a module up to four modules. Readers find a symbol by
/// its finders, so this is the margin that counts; for codes whose quiet
/// zone is free of decoration it equals the margin around the symbol.
int32_t MeasureQuietZone(const Frame& f) {
  const int32_t far = f.size - 7;
  int32_t margin = kIsoQuietZone * kPpm;
  margin = FinderMargin(f, 0, 0, margin);
  margin = FinderMargin(f, far, 0, margin);
  margin = FinderMargin(f, 0, far, margin);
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

void MeasurePass(const Subject& subject, const Frame& f, Measurements& out) {
  Measurements m;
  MeasureModules(subject, f, m);
  m.values.at(Slot(Check::kFinders)) = MeasureFinders(f);
  m.values.at(Slot(Check::kTiming)) = MeasureTiming(f);
  m.values.at(Slot(Check::kAlignment)) = MeasureAlignment(subject, f);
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
  const Subject subject{
      .code = &code,
      .hidden = hidden,
      .info = roles::Classify(code.version),
  };
  const auto frame_of = [&](const raster::Raster& pixels) {
    return Frame{
        .image = &pixels,
        .mask = &mask,
        .offset_x = offset_x,
        .offset_y = offset_y,
        .size = code.size,
    };
  };
  out = {};
  MeasurePass(subject, frame_of(Binarize(image)), out);
  MeasurePass(subject, frame_of(Binarize(Blur(image))), out);
  const Frame drawn = frame_of(image);
  out.values.at(Slot(Check::kInk)) = MeasureInk(subject, drawn);
  const int32_t quiet = MeasureQuietZone(drawn);
  out.values.at(Slot(Check::kQuietZone)) = quiet;
  out.flags |= quiet < kIsoQuietZone * 1000 ? kFlagQuietZoneBelowIso : 0U;
  out.flags |= out.hidden_modules > 0 ? kFlagHiddenModules : 0U;
  out.flags |= geometry.outline.empty() ? 0U : kFlagOutline;
  return true;
}

}
