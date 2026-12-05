/* SPDX-License-Identifier: Apache-2.0 */
/* Decode rates of finder eye shapes (ADR 0030): today's square and
   rounded eyes against squircle frames, flower and petal balls, dotted
   frames and leaf radii, used for finder and alignment patterns alike. Each
   look is drawn on a square code and in a seamless circle and heart, on
   light and dark pages, at 3, 4, 6 and 8 pixels per module, versions from
   1, 4, 10 and 25, clean, box blurred, noisy and in two perspectives; data
   styles (square, circle modules, a spiral pattern) and levels rotate. Read
   by zxing-cpp and the quail reader with and without the second chance;
   the analyzer's verdict is counted too. */
#include <array>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <map>
#include <random>
#include <string>
#include <vector>

#include "analyzer/analyzer.h"
#include "analyzer_suite.h"
#include "corpus.h"
#include "degrade.h"
#include "encoder/encoder.h"
#include "geometry/builder.h"
#include "outlines.h"
#include "raster/rasterizer.h"
#include "read_support.h"
#include "test_support.h"

namespace {

using quail::geometry::EyeShape;
using quail::geometry::EyeStyle;
using quail::geometry::kUnit;
using quail::test::Gray;

constexpr std::array<const char*, 5> kConditions = {"clean", "blur1", "noise",
                                                    "perspective", "tilt"};
constexpr std::array<quail::encoder::EccLevel, 3> kLevels = {
    quail::encoder::EccLevel::kMedium, quail::encoder::EccLevel::kQuartile,
    quail::encoder::EccLevel::kHigh};
constexpr std::array<const char*, 3> kOutlineNames = {"square", "circle",
                                                      "heart"};

struct Look {
  const char* name;
  EyeStyle frame;
  EyeStyle ball;
};

EyeStyle Eye(EyeShape shape) { return {.shape = shape}; }

EyeStyle Rounded(int32_t all) {
  return {.shape = EyeShape::kRounded, .radii = {all, all, all, all}};
}

EyeStyle Leaf(int32_t r) {
  return {.shape = EyeShape::kRounded, .radii = {r, 0, r, 0}, .mirror = true};
}

std::vector<Look> Looks() {
  const int32_t r15 = (kUnit * 3) / 2;
  return {
      {"01 square / square (today)", Eye(EyeShape::kSquare),
       Eye(EyeShape::kSquare)},
      {"02 rounded 1.5 / circle (today)", Rounded(r15), Eye(EyeShape::kCircle)},
      {"03 squircle / squircle", Eye(EyeShape::kSquircle),
       Eye(EyeShape::kSquircle)},
      {"04 squircle / circle", Eye(EyeShape::kSquircle),
       Eye(EyeShape::kCircle)},
      {"05 squircle / flower", Eye(EyeShape::kSquircle),
       Eye(EyeShape::kFlower)},
      {"06 square / flower", Eye(EyeShape::kSquare), Eye(EyeShape::kFlower)},
      {"07 rounded 1.5 / flower", Rounded(r15), Eye(EyeShape::kFlower)},
      {"08 square / petals", Eye(EyeShape::kSquare), Eye(EyeShape::kPetals)},
      {"09 squircle / petals", Eye(EyeShape::kSquircle),
       Eye(EyeShape::kPetals)},
      {"10 dotted / circle", Eye(EyeShape::kDotted), Eye(EyeShape::kCircle)},
      {"11 dotted / square", Eye(EyeShape::kDotted), Eye(EyeShape::kSquare)},
      {"12 leaf 2 / leaf 1", Leaf(2 * kUnit), Leaf(kUnit)},
      {"13 leaf 2.5 / leaf 1", Leaf((kUnit * 5) / 2), Leaf(kUnit)},
      {"14 leaf 3 / leaf 1", Leaf(3 * kUnit), Leaf(kUnit)},
  };
}

quail::geometry::GeometryOptions Options(const Look& look, int outline,
                                         int data) {
  quail::geometry::GeometryOptions o;
  if (outline != 0) {
    o.silhouette = {
        .kind = outline == 1 ? quail::geometry::SilhouetteKind::kCircle
                             : quail::geometry::SilhouetteKind::kPolygon,
        .param = 0,
        .points = outline == 1 ? std::vector<int32_t>{}
                               : quail::test::OutlinePoints("heart"),
        .fit = quail::geometry::SilhouetteFit::kSeamless,
    };
  }
  if (data == 1) {
    o.data = {.shape = quail::geometry::ModuleShape::kCircle, .scale = 870};
  }
  if (data == 2) {
    o.pattern = {.style = quail::geometry::PatternStyle::kSpiral,
                 .pitch = kUnit / 4,
                 .light = 120,
                 .dark = 1050,
                 .patterned_finders = false};
  }
  o.finder_frame = look.frame;
  o.finder_ball = look.ball;
  o.alignment_frame = look.frame;
  o.alignment_ball = look.ball;
  return o;
}

Gray Render(const quail::geometry::Geometry& g, bool dark, int ppm) {
  Gray image = quail::test::FromRaster(quail::raster::Rasterize(g, ppm));
  if (dark && !g.outline.empty()) {
    const quail::geometry::Geometry mask{
        .width = g.width,
        .height = g.height,
        .layers = {{.role = quail::geometry::LayerRole::kData,
                    .path = g.outline}},
        .outline = {}};
    const auto m = quail::raster::Rasterize(mask, ppm);
    for (std::size_t i = 0; i < image.pixels.size(); ++i) {
      image.pixels[i] = m.gray[i] > 127 ? 0 : image.pixels[i];
    }
  }
  return quail::test::WithMargin(image, 24, dark ? 0 : 255);
}

Gray Tilt(const Gray& g, const std::array<double, 8>& to) {
  const double w = g.width;
  const double h = g.height;
  const std::array<double, 8> flat = {0, 0, w, 0, w, h, 0, h};
  std::array<double, 8> tilted{};
  for (std::size_t i = 0; i < 8; ++i) {
    tilted.at(i) = to.at(i) * (i % 2 == 0 ? w : h);
  }
  return quail::test::Warp(g, quail::test::HomographyFromQuads(tilted, flat),
                           g.width, g.height, 128);
}

void Degrade(Gray& image, const std::string& condition, std::mt19937_64& rng) {
  if (condition == "blur1") {
    quail::test::BoxBlur(image, 1);
  }
  if (condition == "noise") {
    quail::test::AddNoise(image, 60, rng);
  }
  if (condition == "perspective") {
    image = Tilt(image, {0.10, 0.08, 0.90, 0.02, 0.96, 0.98, 0.04, 0.90});
  }
  if (condition == "tilt") {
    image = Tilt(image, {0.02, 0.12, 0.92, 0.0, 1.0, 0.86, 0.08, 0.97});
  }
}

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

std::string Short(const char* name) {
  const std::string s(name);
  return s.substr(0, s.find(' '));
}

}

int main() {
  std::map<std::string, Row> by_look;
  std::map<std::string, Row> by_condition;
  std::map<std::string, Row> by_ppm;
  std::map<std::string, Row> by_outline;
  std::map<std::string, std::array<int, 3>> verdicts;
  int n = 0;
  int wrong = 0;
  const auto thresholds = quail::analyzer::DefaultThresholds();
  for (const Look& look : Looks()) {
    for (int outline = 0; outline < 3; ++outline) {
      for (const bool page : {false, true}) {
        for (const int ppm : {3, 4, 6, 8}) {
          for (const int version : {1, 4, 10, 25}) {
            for (const char* condition : kConditions) {
              const int p = n % 3;
              const int data = (n / 3) % 3;
              ++n;
              quail::encoder::EncodeOptions eo;
              eo.ecc = kLevels.at(static_cast<std::size_t>(p));
              eo.min_version = version;
              const auto payload = quail::test::CorpusPayload(p);
              const auto code = quail::encoder::EncodeText(payload, eo).value();
              quail::geometry::Geometry g;
              if (!quail::geometry::BuildGeometry(
                      code, Options(look, outline, data), g)) {
                std::printf("refused %s\n", look.name);
                return 1;
              }
              quail::analyzer::Measurements m;
              if (quail::analyzer::Measure(code, {}, g, m)) {
                const auto verdict =
                    quail::analyzer::Judge(m, thresholds).verdict;
                ++verdicts[look.name].at(static_cast<std::size_t>(verdict));
              }
              Gray image = Render(g, page && outline != 0, ppm);
              quail::test::Remap(image, 30, 225);
              std::mt19937_64 rng(
                  quail::test::SeedOf(std::to_string(n) + condition));
              Degrade(image, condition, rng);
              wrong += QuailWrong(image, payload) ? 1 : 0;
              const bool zx = quail::test::ZxingReads(image, payload);
              const bool plain = quail::test::QuailReads(image, payload, false);
              const bool second = quail::test::QuailReads(image, payload, true);
              const std::string id = Short(look.name);
              for (auto* row :
                   {&by_look[look.name], &by_condition[id + " / " + condition],
                    &by_ppm[id + " / " + std::to_string(ppm) + " px"],
                    &by_outline[id + " / " +
                                kOutlineNames.at(
                                    static_cast<std::size_t>(outline))]}) {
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
  }
  std::printf("Finder eye shapes (ADR 0030), wrong payloads: %d\n", wrong);
  Print("Frame / ball", by_look);
  Print("Look / condition", by_condition);
  Print("Look / pixels per module", by_ppm);
  Print("Look / outline", by_outline);
  std::printf("\n| Frame / ball | analyzer ok | risky | failing |\n");
  std::printf("|---|---|---|---|\n");
  for (const auto& [k, v] : verdicts) {
    std::printf("| %s | %d | %d | %d |\n", k.c_str(), v[0], v[1], v[2]);
  }
  return 0;
}
