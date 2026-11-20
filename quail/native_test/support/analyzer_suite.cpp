/* SPDX-License-Identifier: Apache-2.0 */
#include "analyzer_suite.h"

#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <random>
#include <string>
#include <utility>
#include <vector>

#include "ReadBarcode.h"
#include "corpus.h"
#include "degrade.h"
#include "encoder/encoder.h"
#include "outlines.h"
#include "raster/rasterizer.h"
#include "roles/roles.h"
#include "solver/logo_solver.h"

namespace quail::test {
namespace {

using geometry::EyeShape;
using geometry::EyeStyle;
using geometry::kUnit;
using geometry::ModuleShape;
using geometry::ModuleStyle;
using geometry::SilhouetteFit;
using geometry::SilhouetteKind;
using geometry::SilhouetteSpec;

constexpr std::array<int, 15> kVersions = {1,  2,  3,  4,  5,  6,  7, 8,
                                           10, 13, 17, 22, 27, 33, 40};
constexpr uint8_t kInk = 30;
constexpr uint8_t kPaper = 225;

int Pick(std::mt19937_64& rng, int count) {
  return static_cast<int>(rng() % static_cast<uint64_t>(count));
}

ModuleStyle RandomModule(std::mt19937_64& rng) {
  const auto shape = static_cast<ModuleShape>(Pick(rng, 6));
  const bool merged =
      shape == ModuleShape::kConnected || shape == ModuleShape::kLiquid;
  const int32_t scale = merged ? kUnit : (kUnit * (3 + Pick(rng, 8))) / 10;
  const int32_t limit = merged ? kUnit / 2 : scale / 2;
  return {.shape = shape,
          .scale = scale,
          .radius = static_cast<int32_t>(rng() % (limit + 1))};
}

EyeStyle RandomEye(std::mt19937_64& rng, bool frame) {
  constexpr std::array<EyeShape, 4> kFrames = {
      EyeShape::kSquare, EyeShape::kRounded, EyeShape::kCircle,
      EyeShape::kAsData};
  constexpr std::array<EyeShape, 5> kBalls = {
      EyeShape::kSquare, EyeShape::kRounded, EyeShape::kCircle,
      EyeShape::kDiamond, EyeShape::kAsData};
  const EyeShape shape =
      frame ? kFrames.at(Pick(rng, 4)) : kBalls.at(Pick(rng, 5));
  const int32_t most = frame ? 3 * kUnit : (3 * kUnit) / 2;
  EyeStyle out{.shape = shape, .radii = {0, 0, 0, 0}, .mirror = true};
  for (int32_t& r : out.radii) {
    r = static_cast<int32_t>(rng() % static_cast<uint64_t>(most + 1));
  }
  return out;
}

SilhouetteSpec RandomSilhouette(std::mt19937_64& rng) {
  const auto fit =
      Pick(rng, 2) == 0 ? SilhouetteFit::kSymbol : SilhouetteFit::kQuietZone;
  const int kind = Pick(rng, 9);
  if (kind < 4) {
    constexpr std::array<SilhouetteKind, 4> kKinds = {
        SilhouetteKind::kCircle, SilhouetteKind::kRoundedSquare,
        SilhouetteKind::kSquircle, SilhouetteKind::kSquircle};
    constexpr std::array<int32_t, 4> kParams = {0, 400, 4, 8};
    const auto k = static_cast<std::size_t>(kind);
    return {
        .kind = kKinds.at(k), .param = kParams.at(k), .points = {}, .fit = fit};
  }
  constexpr std::array<const char*, 4> kPresets = {"heart", "star", "shield",
                                                   "speech-bubble"};
  auto points = kind < 8 ? OutlinePoints(kPresets.at(kind - 4))
                         : RandomOutline(static_cast<uint32_t>(rng()), 16);
  return {.kind = SilhouetteKind::kPolygon,
          .param = 0,
          .points = std::move(points),
          .fit = fit};
}

std::vector<uint8_t> LogoMask(const encoder::QrCode& code, int32_t side) {
  std::vector<uint8_t> out(code.modules.size(), 0);
  const auto info = roles::Classify(code.version);
  const int32_t start = (code.size - side) / 2;
  for (int32_t y = start; y < start + side; ++y) {
    for (int32_t x = start; x < start + side; ++x) {
      const auto i = static_cast<std::size_t>((y * code.size) + x);
      out[i] = info[i].role == roles::Role::kData ? 1 : 0;
    }
  }
  return out;
}

void PaintLogo(const SuiteCase& c, Gray& image, int32_t origin, int ppm,
               uint8_t ink, std::mt19937_64& rng) {
  const int32_t start = (c.code.size - c.logo) / 2;
  const int32_t x0 = ((origin + start) * ppm) + (ppm / 2);
  const int32_t x1 = ((origin + start + c.logo) * ppm) - (ppm / 2);
  const int block = ppm > 1 ? ppm / 2 : 1;
  for (int32_t y = x0; y < x1; y += block) {
    for (int32_t x = x0; x < x1; x += block) {
      const uint8_t v = Pick(rng, 2) == 0 ? ink : kPaper;
      for (int32_t dy = y; dy < y + block && dy < x1; ++dy) {
        for (int32_t dx = x; dx < x + block && dx < x1; ++dx) {
          image.pixels[static_cast<std::size_t>((dy * image.width) + dx)] = v;
        }
      }
    }
  }
}

}

SuiteCase MakeCase(uint64_t seed, int index) {
  const std::string id =
      "s" + std::to_string(seed) + "-" + std::to_string(index);
  std::mt19937_64 rng(SeedOf(id));
  SuiteCase c{.id = id};
  encoder::EncodeOptions eo;
  eo.ecc = static_cast<encoder::EccLevel>(Pick(rng, 4));
  eo.min_version = kVersions.at(static_cast<std::size_t>(Pick(rng, 15)));
  eo.boost_ecc = false;
  const int length = 1 + Pick(rng, 7);
  for (int i = 0; i < length; ++i) {
    c.payload.push_back(static_cast<uint8_t>('a' + Pick(rng, 26)));
  }
  c.code = encoder::EncodeText(c.payload, eo).value();
  auto& o = c.options;
  o.data = RandomModule(rng);
  o.timing_as_data = Pick(rng, 7) != 0;
  o.timing = o.timing_as_data ? o.data : RandomModule(rng);
  o.finder_frame = RandomEye(rng, true);
  o.finder_ball = RandomEye(rng, false);
  o.alignment_frame = RandomEye(rng, true);
  o.alignment_ball = RandomEye(rng, false);
  o.quiet_zone = Pick(rng, 5);
  if (Pick(rng, 5) < 2) {
    o.silhouette = RandomSilhouette(rng);
    o.outer_padding = Pick(rng, 3);
  }
  o.decoration_seed = static_cast<uint32_t>(index);
  if (Pick(rng, 10) < 3) {
    c.logo = 2 + Pick(rng, (c.code.size / 2) - 1);
    const solver::LogoRequest logo{
        .center_x = (c.code.size * kUnit) / 2,
        .center_y = (c.code.size * kUnit) / 2,
        .width = c.logo * kUnit,
        .height = c.logo * kUnit,
        .budget_numerator = 1,
        .budget_denominator = 2,
    };
    auto solution = solver::SolveLogo(c.code.version, c.code.ecc, logo);
    const bool fits = solution.verdict == solver::LogoVerdict::kFits;
    c.logo_fit = fits ? analyzer::LogoFit::kWithinBudget
                      : analyzer::LogoFit::kBeyondBudget;
    o.hidden = fits ? std::move(solution.excavated) : LogoMask(c.code, c.logo);
  }
  c.dark_page = Pick(rng, 5) == 0;
  return c;
}

SuiteCase MakeEnvelopeCase(uint64_t seed, int index) {
  for (int attempt = 0;; ++attempt) {
    SuiteCase c = MakeCase(seed, (index * 4096) + attempt);
    const analyzer::EnvelopeInput input{.logo = c.logo_fit};
    if (analyzer::CheckEnvelope(c.options, input) == 0) {
      return c;
    }
  }
}

uint8_t InkForContrast(double ratio) {
  const auto linear = [](double v) {
    const double s = v / 255.0;
    return s <= 0.04045 ? s / 12.92 : std::pow((s + 0.055) / 1.055, 2.4);
  };
  const double target = ((linear(kPaper) + 0.05) / ratio) - 0.05;
  int best = 0;
  for (int v = 0; v <= kPaper; ++v) {
    if (linear(v) <= target) {
      best = v;
    }
  }
  return static_cast<uint8_t>(best);
}

Gray RenderCase(const SuiteCase& c, const geometry::Geometry& geometry, int ppm,
                bool capture, uint8_t ink) {
  Gray image = FromRaster(raster::Rasterize(geometry, ppm));
  Remap(image, ink, kPaper);
  const uint8_t page = c.dark_page ? ink : 255;
  if (!geometry.outline.empty()) {
    const geometry::Geometry mask{
        .width = geometry.width,
        .height = geometry.height,
        .layers = {{.role = geometry::LayerRole::kData,
                    .path = geometry.outline}},
        .outline = {}};
    const auto m = raster::Rasterize(mask, ppm);
    for (std::size_t i = 0; i < image.pixels.size(); ++i) {
      image.pixels[i] = m.gray[i] > 127 ? page : image.pixels[i];
    }
  }
  std::mt19937_64 rng(SeedOf(c.id + "-render"));
  if (c.logo > 0) {
    const int32_t origin = ((geometry.width / kUnit) - c.code.size) / 2;
    PaintLogo(c, image, origin, ppm, ink, rng);
  }
  Gray out = WithMargin(image, 4 * ppm, page);
  if (capture) {
    BoxBlur(out, 1);
    AddNoise(out, 12, rng);
  }
  return out;
}

bool ZxingReads(const Gray& image, const std::vector<uint8_t>& payload) {
  const ZXing::ImageView view(image.pixels.data(), image.width, image.height,
                              ZXing::ImageFormat::Lum);
  const auto options = ZXing::ReaderOptions()
                           .formats(ZXing::BarcodeFormat::QRCode)
                           .tryHarder(true)
                           .tryInvert(false);
  const auto barcode = ZXing::ReadBarcode(view, options);
  return barcode.isValid() && barcode.bytes() == payload;
}

bool QuailReads(const Gray& image, const std::vector<uint8_t>& payload,
                bool second_chance) {
  auto o = DefaultReadOptions();
  o.max_symbols = 4;
  o.second_chance = second_chance ? 1 : 0;
  std::vector<ReadSymbol> out;
  ReadFrame(FrameOf(image.pixels, image.width, image.height, image.width), o,
            out);
  for (const auto& s : out) {
    if (s.error == 0 && s.bytes == payload) {
      return true;
    }
  }
  return false;
}

}
