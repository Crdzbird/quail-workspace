/* SPDX-License-Identifier: Apache-2.0 */
#include <array>
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <map>
#include <random>
#include <string>
#include <utility>
#include <vector>

#include "c_api/quail.h"
#include "corpus.h"
#include "degrade.h"
#include "encoder/encoder.h"
#include "geometry/builder.h"
#include "raster/rasterizer.h"
#include "read_support.h"
#include "style_catalog.h"

namespace {

using quail::test::Gray;

constexpr std::array<const char*, 4> kConditions = {"clean", "blur1", "noise",
                                                    "perspective"};
constexpr std::array<quail::encoder::EccLevel, 3> kLevels = {
    quail::encoder::EccLevel::kMedium, quail::encoder::EccLevel::kQuartile,
    quail::encoder::EccLevel::kHigh};

Gray Render(const quail::geometry::Geometry& g, bool dark) {
  Gray image = quail::test::FromRaster(quail::raster::Rasterize(g, 4));
  if (dark && !g.outline.empty()) {
    quail::geometry::Geometry mask{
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

std::pair<bool, bool> Read(const Gray& g, const std::vector<uint8_t>& payload,
                           bool second) {
  auto o = quail::test::DefaultReadOptions();
  o.max_symbols = 4;
  o.second_chance = second ? 1 : 0;
  std::vector<quail::test::ReadSymbol> out;
  quail::test::ReadFrame(
      quail::test::FrameOf(g.pixels, g.width, g.height, g.width), o, out);
  bool decoded = false;
  bool wrong = false;
  for (const auto& s : out) {
    if (s.error == 0) {
      decoded = decoded || s.bytes == payload;
      wrong = wrong || s.bytes != payload;
    }
  }
  return {decoded, wrong};
}

void Sizes() {
  std::printf(
      "\n| Outline | v3 symbol / quiet zone | v10 symbol / quiet zone "
      "| v40 build ms |\n|---|---|---|---|\n");
  for (const auto& style : quail::test::SilhouetteCatalog()) {
    if (style.name.find("quiet-zone") != std::string::npos ||
        style.name.find("padding") != std::string::npos) {
      continue;
    }
    std::string row = "| " + style.name.substr(8) + " |";
    double millis = 0;
    for (const int version : {3, 10, 40}) {
      quail::encoder::EncodeOptions eo;
      eo.min_version = version;
      const auto code =
          quail::encoder::EncodeText(quail::test::CorpusPayload(0), eo).value();
      std::array<int32_t, 2> widths{};
      for (const auto fit : {quail::geometry::SilhouetteFit::kSymbol,
                             quail::geometry::SilhouetteFit::kQuietZone}) {
        auto o = style.options;
        o.silhouette.fit = fit;
        quail::geometry::Geometry g;
        const auto start = std::chrono::steady_clock::now();
        quail::geometry::BuildGeometry(code, o, g);
        const auto end = std::chrono::steady_clock::now();
        widths.at(static_cast<std::size_t>(fit)) = g.width / 1024;
        if (version == 40 && fit == quail::geometry::SilhouetteFit::kSymbol) {
          millis =
              std::chrono::duration<double, std::milli>(end - start).count();
        }
      }
      if (version != 40) {
        row += " " + std::to_string(widths[0]) + " / " +
               std::to_string(widths[1]) + " |";
      }
    }
    std::printf("%s %.2f |\n", row.c_str(), millis);
  }
}

}

int main() {
  std::map<std::string, std::array<int, 3>> by_shape;
  std::map<std::string, std::array<int, 3>> by_zone;
  std::vector<std::string> failures;
  int wrong = 0;
  int built = 0;
  int refused = 0;
  int n = 0;
  for (const auto& style : quail::test::SilhouetteCatalog()) {
    for (const int qz : {4, 2, 1}) {
      for (const bool dark : {false, true}) {
        for (const char* condition : kConditions) {
          const int p = n++ % 3;
          quail::encoder::EncodeOptions eo;
          eo.ecc = kLevels.at(static_cast<std::size_t>(p));
          const auto payload = quail::test::CorpusPayload(p);
          const auto code = quail::encoder::EncodeText(payload, eo).value();
          auto options = style.options;
          options.quiet_zone = qz;
          quail::geometry::Geometry g;
          if (!quail::geometry::BuildGeometry(code, options, g)) {
            ++refused;
            continue;
          }
          ++built;
          Gray image = Render(g, dark);
          quail::test::Remap(image, 30, 225);
          std::mt19937_64 rng(quail::test::SeedOf(style.name + condition));
          const std::string c = condition;
          if (c == "blur1") {
            quail::test::BoxBlur(image, 1);
          } else if (c == "noise") {
            quail::test::AddNoise(image, 60, rng);
          } else if (c == "perspective") {
            image = Perspective(image);
          }
          const auto [plain, plain_wrong] = Read(image, payload, false);
          const auto [second, second_wrong] = Read(image, payload, true);
          wrong += (plain_wrong ? 1 : 0) + (second_wrong ? 1 : 0);
          const std::string page = dark ? "dark" : "light";
          for (auto* row :
               {&by_shape[style.name + " / " + page],
                &by_zone["quiet zone " + std::to_string(qz) + " / " + page]}) {
            (*row)[0] += plain ? 1 : 0;
            (*row)[1] += second ? 1 : 0;
            (*row)[2] += 1;
          }
          if (!second) {
            failures.push_back(style.name + " qz" + std::to_string(qz) + " " +
                               page + " " + condition);
          }
        }
      }
    }
  }
  std::printf("Built %d, refused %d, wrong payloads %d\n\n", built, refused,
              wrong);
  std::printf("| Outline / page | zxing-cpp | + second chance | Images |\n");
  std::printf("|---|---|---|---|\n");
  for (const auto& [k, v] : by_shape) {
    std::printf("| %s | %d | %d | %d |\n", k.c_str(), v[0], v[1], v[2]);
  }
  std::printf(
      "\n| Quiet zone / page | zxing-cpp | + second chance | Images |\n");
  std::printf("|---|---|---|---|\n");
  for (const auto& [k, v] : by_zone) {
    std::printf("| %s | %d | %d | %d |\n", k.c_str(), v[0], v[1], v[2]);
  }
  std::printf("\nNot decoded with the second chance: %zu\n", failures.size());
  for (const auto& f : failures) {
    std::printf("- %s\n", f.c_str());
  }
  Sizes();
  return wrong == 0 ? 0 : 1;
}
