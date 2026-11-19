/* SPDX-License-Identifier: Apache-2.0 */
#include "corpus.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <random>
#include <string>
#include <vector>

#include "degrade.h"
#include "encoder/encoder.h"
#include "geometry/builder.h"
#include "logo_render.h"
#include "raster/rasterizer.h"
#include "solver/logo_solver.h"
#include "style_catalog.h"
#include "test_support.h"

namespace quail::test {
namespace {

constexpr std::array<const char*, kDegradeCount> kNames = {
    "clean",    "small",  "blur1",    "blur2",       "noise",
    "contrast", "glare",  "rotate17", "perspective", "inverted",
    "mirrored", "damage", "logo",
};

constexpr std::array<encoder::EccLevel, 3> kLevels = {
    encoder::EccLevel::kMedium, encoder::EccLevel::kQuartile,
    encoder::EccLevel::kHigh};

encoder::QrCode Encode(int payload) {
  encoder::EncodeOptions o;
  o.ecc = kLevels.at(static_cast<std::size_t>(payload));
  return encoder::EncodeText(CorpusPayload(payload), o).value();
}

Gray Styled(const encoder::QrCode& code, const geometry::GeometryOptions& o,
            int ppm) {
  geometry::Geometry g;
  geometry::BuildGeometry(code, o, g);
  return FromRaster(raster::Rasterize(g, ppm));
}

Gray Logo(const encoder::QrCode& code, std::mt19937_64& rng) {
  solver::LogoRequest req;
  req.center_x = code.size * 512;
  req.center_y = code.size * 512;
  req.width = code.size * 1024 / 4;
  req.height = req.width;
  req.shape = solver::LogoShape::kRoundedRect;
  auto s = solver::SolveLogo(code.version, code.ecc, req);
  if (s.verdict != solver::LogoVerdict::kFits && s.max_width > 0) {
    req.width = s.max_width;
    req.height = s.max_height;
    s = solver::SolveLogo(code.version, code.ecc, req);
  }
  return FromRaster(RenderWithLogo(code, req, s.excavated, 4,
                                   {.blur_radius = 0, .noise = 0}, rng));
}

Gray Perspective(const Gray& g) {
  const double w = g.width;
  const double h = g.height;
  const std::array<double, 8> image = {0, 0, w, 0, w, h, 0, h};
  const std::array<double, 8> tilted = {0.10 * w, 0.08 * h, 0.90 * w, 0.02 * h,
                                        0.96 * w, 0.98 * h, 0.04 * w, 0.90 * h};
  return Warp(g, HomographyFromQuads(tilted, image), g.width, g.height, 225);
}

Gray Negative(int index, std::mt19937_64& rng) {
  Gray g{.width = 320, .height = 240, .pixels = {}};
  g.pixels.assign(320 * 240, 255);
  for (int y = 0; y < g.height; ++y) {
    for (int x = 0; x < g.width; ++x) {
      const bool dark = index % 3 == 0   ? rng() % 2 == 0
                        : index % 3 == 1 ? ((x / 8) + (y / 8)) % 2 == 0
                                         : (y / 6) % 3 == 0 && x % 37 > 5;
      g.pixels[static_cast<std::size_t>((y * g.width) + x)] = dark ? 0 : 255;
    }
  }
  return g;
}

}

uint64_t SeedOf(const std::string& id) {
  uint64_t h = 14695981039346656037ULL;
  for (const char c : id) {
    h = (h ^ static_cast<uint8_t>(c)) * 1099511628211ULL;
  }
  return h;
}

std::string DegradeName(Degrade d) {
  return kNames.at(static_cast<std::size_t>(d));
}

std::vector<uint8_t> CorpusPayload(int i) {
  switch (i) {
    case 0:
      return Bytes("https://example.com/quail/m7?id=42");
    case 1:
      return Bytes(
          "Quail reader corpus: medium payload with Unicode "
          "\xC3\xA9\xE6\xBC\xA2\xE5\xAD\x97 and punctuation, 1234567890.");
    default:
      return Bytes(
          std::string("LONG PAYLOAD FOR VERSION SPREAD 0123456789 abcdef ") +
          std::string(380, 'q'));
  }
}

std::vector<CorpusEntry> CorpusEntries() {
  std::vector<CorpusEntry> out;
  const auto styles = StyleCatalog();
  for (std::size_t s = 0; s < styles.size(); ++s) {
    for (int d = 0; d < kDegradeCount; ++d) {
      const auto deg = static_cast<Degrade>(d);
      CorpusEntry e;
      e.style = s;
      e.degrade = deg;
      e.payload = static_cast<int>((s + static_cast<std::size_t>(d)) % 3);
      e.id = styles[s].name + "/" + DegradeName(deg) + "/p" +
             std::to_string(e.payload);
      e.hint = deg == Degrade::kSmall         ? "moveCloser"
               : deg == Degrade::kBlur2       ? "holdSteady"
               : deg == Degrade::kLowContrast ? "moreLight"
               : deg == Degrade::kGlare       ? "reduceGlare"
               : deg == Degrade::kPerspective ? "tiltLess"
                                              : "";
      out.push_back(e);
    }
  }
  for (int n = 0; n < 30; ++n) {
    out.push_back({.id = "negative/" + std::to_string(n),
                   .style = static_cast<std::size_t>(n),
                   .degrade = Degrade::kClean,
                   .payload = 0,
                   .has_code = false,
                   .hint = ""});
  }
  return out;
}

Gray RenderEntry(const CorpusEntry& entry) {
  std::mt19937_64 rng(SeedOf(entry.id));
  if (!entry.has_code) {
    return Negative(static_cast<int>(entry.style), rng);
  }
  const auto code = Encode(entry.payload);
  const auto style = StyleCatalog().at(entry.style).options;
  const Degrade d = entry.degrade;
  Gray g = d == Degrade::kLogo
               ? Logo(code, rng)
               : Styled(code, style, d == Degrade::kSmall ? 2 : 4);
  const bool warped = d == Degrade::kRotate || d == Degrade::kPerspective;
  g = WithMargin(g, warped ? 24 + (g.width / 4) : 24);
  Remap(g, 30, 225);
  switch (d) {
    case Degrade::kBlur1:
      BoxBlur(g, 1);
      break;
    case Degrade::kBlur2:
      BoxBlur(g, 2);
      break;
    case Degrade::kNoise:
      AddNoise(g, 60, rng);
      break;
    case Degrade::kLowContrast:
      Remap(g, 60, 120);
      break;
    case Degrade::kGlare:
      Glare(g, g.width * 3 / 5, g.height / 2, g.width / 12);
      break;
    case Degrade::kRotate:
      g = Warp(g, RotationAbout(17, g.width, g.height), g.width, g.height, 225);
      break;
    case Degrade::kPerspective:
      g = Perspective(g);
      break;
    case Degrade::kInverted:
      Invert(g);
      break;
    case Degrade::kMirrored:
      Mirror(g);
      break;
    case Degrade::kDamage:
      Damage(g, g.width / 2, g.height / 2, g.width / 9, rng);
      break;
    case Degrade::kClean:
    case Degrade::kSmall:
    case Degrade::kLogo:
      break;
  }
  return g;
}

}
