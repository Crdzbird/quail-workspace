/* SPDX-License-Identifier: Apache-2.0 */
/* Decode rates of seamless silhouettes (ADR 0024), with and without the
   finder guard: every outline of the silhouette catalog, three module
   styles, light and dark pages, four capture conditions, read by
   zxing-cpp and by the quail reader with and without the second chance. */
#include <array>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <map>
#include <random>
#include <string>
#include <utility>
#include <vector>

#include "analyzer_suite.h"
#include "corpus.h"
#include "degrade.h"
#include "encoder/encoder.h"
#include "geometry/builder.h"
#include "raster/rasterizer.h"
#include "read_support.h"
#include "style_catalog.h"

namespace {

using quail::geometry::kUnit;
using quail::geometry::ModuleShape;
using quail::test::Gray;

constexpr std::array<const char*, 4> kConditions = {"clean", "blur1", "noise",
                                                    "perspective"};
constexpr std::array<quail::encoder::EccLevel, 3> kLevels = {
    quail::encoder::EccLevel::kMedium, quail::encoder::EccLevel::kQuartile,
    quail::encoder::EccLevel::kHigh};

struct ModuleCase {
  const char* name;
  quail::geometry::ModuleStyle style;
};

constexpr std::array<ModuleCase, 3> kModules = {{
    {"squares", {ModuleShape::kSquare, kUnit, 0}},
    {"dots", {ModuleShape::kCircle, (kUnit * 85) / 100, 0}},
    {"liquid", {ModuleShape::kLiquid, kUnit, kUnit / 2}},
}};

Gray Render(const quail::geometry::Geometry& g, bool dark) {
  Gray image = quail::test::FromRaster(quail::raster::Rasterize(g, 4));
  if (dark && !g.outline.empty()) {
    const quail::geometry::Geometry mask{
        .width = g.width,
        .height = g.height,
        .layers = {{.role = quail::geometry::LayerRole::kData,
                    .path = g.outline}},
        .outline = {}};
    const auto m = quail::raster::Rasterize(mask, 4);
    for (std::size_t i = 0; i < image.pixels.size(); ++i) {
      image.pixels[i] = m.gray[i] > 127 ? 0 : image.pixels[i];
    }
  }
  return quail::test::WithMargin(image, 24, dark ? 0 : 255);
}

Gray Perspective(const Gray& g) {
  const double w = g.width;
  const double h = g.height;
  const std::array<double, 8> image = {0, 0, w, 0, w, h, 0, h};
  const std::array<double, 8> tilted = {0.10 * w, 0.08 * h, 0.90 * w, 0.02 * h,
                                        0.96 * w, 0.98 * h, 0.04 * w, 0.90 * h};
  return quail::test::Warp(g, quail::test::HomographyFromQuads(tilted, image),
                           g.width, g.height, 128);
}

void Degrade(Gray& image, const std::string& condition, std::mt19937_64& rng) {
  if (condition == "blur1") {
    quail::test::BoxBlur(image, 1);
  } else if (condition == "noise") {
    quail::test::AddNoise(image, 60, rng);
  } else if (condition == "perspective") {
    image = Perspective(image);
  }
}

/// Whether the quail reader returns any payload other than [payload].
bool QuailWrong(const Gray& image, const std::vector<uint8_t>& payload) {
  auto o = quail::test::DefaultReadOptions();
  o.max_symbols = 4;
  std::vector<quail::test::ReadSymbol> out;
  quail::test::ReadFrame(quail::test::FrameOf(image.pixels, image.width,
                                              image.height, image.width),
                         o, out);
  for (const auto& s : out) {
    if (s.error == 0 && s.bytes != payload) {
      return true;
    }
  }
  return false;
}

/// zxing-cpp, quail without and with the second chance, images.
using Row = std::array<int, 4>;

void Print(const char* title, const std::map<std::string, Row>& rows) {
  std::printf("\n| %s | zxing-cpp | quail | quail + second chance | Images |\n",
              title);
  std::printf("|---|---|---|---|---|\n");
  for (const auto& [k, v] : rows) {
    std::printf("| %s | %d | %d | %d | %d |\n", k.c_str(), v[0], v[1], v[2],
                v[3]);
  }
}

}

int main() {
  std::map<std::string, Row> by_guard;
  std::map<std::string, Row> by_outline;
  std::map<std::string, Row> by_module;
  int n = 0;
  int wrong = 0;
  for (const auto& style : quail::test::SilhouetteCatalog()) {
    if (style.name.find("quiet-zone") != std::string::npos) {
      continue;
    }
    for (const auto& module : kModules) {
      for (const bool guard : {true, false}) {
        for (const bool dark : {false, true}) {
          for (const char* condition : kConditions) {
            const int p = n++ % 3;
            quail::encoder::EncodeOptions eo;
            eo.ecc = kLevels.at(static_cast<std::size_t>(p));
            const auto payload = quail::test::CorpusPayload(p);
            const auto code = quail::encoder::EncodeText(payload, eo).value();
            auto o = style.options;
            o.silhouette.fit = quail::geometry::SilhouetteFit::kSeamless;
            o.silhouette.finder_guard = guard;
            o.data = module.style;
            quail::geometry::Geometry g;
            if (!quail::geometry::BuildGeometry(code, o, g)) {
              std::printf("refused %s\n", style.name.c_str());
              continue;
            }
            Gray image = Render(g, dark);
            quail::test::Remap(image, 30, 225);
            std::mt19937_64 rng(quail::test::SeedOf(style.name + condition));
            Degrade(image, condition, rng);
            const bool zx = quail::test::ZxingReads(image, payload);
            const bool plain = quail::test::QuailReads(image, payload, false);
            const bool second = quail::test::QuailReads(image, payload, true);
            wrong += QuailWrong(image, payload) ? 1 : 0;
            const std::string page = dark ? " / dark" : " / light";
            const std::string g_key = guard ? "guard" : "no guard";
            for (auto* row :
                 {&by_guard[g_key + page],
                  &by_outline[style.name + " / " + g_key],
                  &by_module[std::string(module.name) + " / " + g_key]}) {
              (*row)[0] += zx ? 1 : 0;
              (*row)[1] += plain ? 1 : 0;
              (*row)[2] += second ? 1 : 0;
              (*row)[3] += 1;
            }
          }
        }
      }
    }
  }
  std::printf("Seamless silhouettes (ADR 0024), wrong payloads: %d\n", wrong);
  Print("Finder guard / page", by_guard);
  Print("Module style / guard", by_module);
  Print("Outline / guard", by_outline);
  return 0;
}
