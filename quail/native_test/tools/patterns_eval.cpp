/* SPDX-License-Identifier: Apache-2.0 */
/* Decode rates of pattern styles (ADR 0029): every style at three pitches,
   three dark coverages and both finder modes, on a square code and in a
   seamless circle and heart, light and dark pages, four capture
   conditions, at 6 pixels per module, read by zxing-cpp and by the quail
   reader with and without the second chance. With "samples DIR" it writes
   one 12 pixel per module PGM per style instead. */
#include <array>
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <map>
#include <random>
#include <string>
#include <vector>

#include "analyzer_suite.h"
#include "corpus.h"
#include "degrade.h"
#include "encoder/encoder.h"
#include "export/svg_writer.h"
#include "geometry/builder.h"
#include "geometry/path_ir.h"
#include "outlines.h"
#include "raster/rasterizer.h"
#include "read_support.h"
#include "test_support.h"

namespace {

using quail::geometry::kUnit;
using quail::test::Gray;

constexpr std::array<const char*, 4> kConditions = {"clean", "blur1", "noise",
                                                    "perspective"};
constexpr std::array<quail::encoder::EccLevel, 3> kLevels = {
    quail::encoder::EccLevel::kMedium, quail::encoder::EccLevel::kQuartile,
    quail::encoder::EccLevel::kHigh};

using quail::geometry::PatternStyle;

constexpr std::array<const char*, 8> kStyleNames = {
    "none",    "spiral",  "concentric", "wave lines",
    "rosette", "mandala", "op art",     "halftone",
};

Gray Render(const quail::geometry::Geometry& g, bool dark, int ppm = 6) {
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

quail::geometry::GeometryOptions Outline(int which) {
  quail::geometry::GeometryOptions o;
  if (which == 0) {
    return o;
  }
  o.silhouette = {
      .kind = which == 1 ? quail::geometry::SilhouetteKind::kCircle
                         : quail::geometry::SilhouetteKind::kPolygon,
      .param = 0,
      .points = which == 1 ? std::vector<int32_t>{}
                           : quail::test::OutlinePoints("heart"),
      .fit = quail::geometry::SilhouetteFit::kSeamless,
  };
  return o;
}

constexpr std::array<const char*, 3> kOutlineNames = {"square", "circle",
                                                      "heart"};

void WritePgm(const std::string& path, const Gray& g) {
  std::FILE* f = std::fopen(path.c_str(), "wb");
  if (f == nullptr) {
    return;
  }
  std::fprintf(f, "P5\n%d %d\n255\n", g.width, g.height);
  std::fwrite(g.pixels.data(), 1, g.pixels.size(), f);
  std::fclose(f);
}

void Samples(const std::string& dir) {
  quail::encoder::EncodeOptions eo;
  eo.ecc = quail::encoder::EccLevel::kHigh;
  eo.min_version = 4;
  const auto code = quail::encoder::EncodeText(
                        quail::test::Bytes("https://example.com/patterns"), eo)
                        .value();
  for (int style = 1; style <= 7; ++style) {
    for (const int32_t dark : {900, 1050}) {
      auto o = Outline(1);
      o.pattern = {.style = static_cast<PatternStyle>(style),
                   .pitch = style == 7 ? kUnit / 2 : kUnit / 3,
                   .light = 120,
                   .dark = dark,
                   .patterned_finders = true};
      quail::geometry::Geometry g;
      if (!quail::geometry::BuildGeometry(code, o, g)) {
        std::printf("refused %d\n", style);
        continue;
      }
      Gray image = quail::test::FromRaster(quail::raster::Rasterize(g, 12));
      WritePgm(dir + "/pattern-" + std::to_string(style) + "-" +
                   std::to_string(dark) + ".pgm",
               quail::test::WithMargin(image, 24, 255));
    }
  }
}

/// The envelope candidates (ADR 0029) at 4, 6 and 8 pixels per module.
void Confirm(bool baseline) {
  std::map<std::string, Row> rows;
  int n = 0;
  int wrong = 0;
  for (int style = baseline ? 0 : 1; style <= (baseline ? 0 : 7); ++style) {
    const bool dots = style == 7;
    for (const int32_t pitch : dots ? std::vector<int32_t>{256, 341, 512}
                                    : std::vector<int32_t>{256}) {
      for (const int32_t dark :
           dots ? std::vector<int32_t>{900, 1000, 1050}
                : (baseline ? std::vector<int32_t>{1050}
                            : std::vector<int32_t>{1000, 1050})) {
        for (const bool finders : {false, true}) {
          if (baseline && finders) {
            continue;
          }
          for (const int ppm : {4, 6, 8}) {
            for (int outline = 0; outline < 3; ++outline) {
              for (const bool page : {false, true}) {
                for (const char* condition : kConditions) {
                  const int p = n++ % 3;
                  quail::encoder::EncodeOptions eo;
                  eo.ecc = kLevels.at(static_cast<std::size_t>(p));
                  const auto payload = quail::test::CorpusPayload(p);
                  const auto code =
                      quail::encoder::EncodeText(payload, eo).value();
                  auto o = Outline(outline);
                  o.pattern = {.style = static_cast<PatternStyle>(style),
                               .pitch = pitch,
                               .light = 120,
                               .dark = dark,
                               .patterned_finders = finders};
                  quail::geometry::Geometry g;
                  quail::geometry::BuildGeometry(code, o, g);
                  Gray image = Render(g, page && outline != 0, ppm);
                  quail::test::Remap(image, 30, 225);
                  std::mt19937_64 rng(
                      quail::test::SeedOf(std::to_string(n) + condition));
                  Degrade(image, condition, rng);
                  wrong += QuailWrong(image, payload) ? 1 : 0;
                  auto& row = rows[std::string(kStyleNames.at(
                                       static_cast<std::size_t>(style))) +
                                   " / pitch " + std::to_string(pitch) +
                                   " / dark " + std::to_string(dark) +
                                   (finders ? " / finders patterned"
                                            : " / finders solid")];
                  row[0] += quail::test::ZxingReads(image, payload) ? 1 : 0;
                  row[1] +=
                      quail::test::QuailReads(image, payload, false) ? 1 : 0;
                  row[2] +=
                      quail::test::QuailReads(image, payload, true) ? 1 : 0;
                  row[3] += 1;
                }
              }
            }
          }
        }
      }
    }
  }
  std::printf("Envelope candidates (ADR 0029), wrong payloads: %d\n", wrong);
  Print("Style / pitch (units) / dark / finders", rows);
}

/// Build time and path IR and SVG sizes per style and version.
void Sizes() {
  std::printf(
      "| Style | version | pitch | build ms | path IR bytes | SVG bytes |\n"
      "|---|---|---|---|---|---|\n");
  for (const int version : {2, 10, 25}) {
    quail::encoder::EncodeOptions eo;
    eo.min_version = version;
    const auto code = quail::encoder::EncodeText(
                          quail::test::Bytes("https://example.com/sizes"), eo)
                          .value();
    for (int style = 0; style <= 7; ++style) {
      for (const int32_t pitch :
           {kUnit / 4, style == 7 ? kUnit / 2 : kUnit / 3}) {
        if (style == 0 && pitch != kUnit / 4) {
          continue;
        }
        quail::geometry::GeometryOptions o;
        o.pattern = {.style = static_cast<PatternStyle>(style),
                     .pitch = pitch,
                     .light = 120,
                     .dark = 1050,
                     .patterned_finders = false};
        quail::geometry::Geometry g;
        const auto start = std::chrono::steady_clock::now();
        for (int i = 0; i < 5; ++i) {
          quail::geometry::BuildGeometry(code, o, g);
        }
        const auto micros =
            std::chrono::duration_cast<std::chrono::microseconds>(
                std::chrono::steady_clock::now() - start)
                .count();
        std::printf("| %s | %d | %s | %.2f | %zu | %zu |\n",
                    style == 0
                        ? "squares"
                        : kStyleNames.at(static_cast<std::size_t>(style)),
                    version, style == 0 ? "-" : std::to_string(pitch).c_str(),
                    static_cast<double>(micros) / 5000.0,
                    quail::geometry::SerializeIr(g).size(),
                    quail::exporter::ExportSvg(g, {}).size());
      }
    }
  }
}

}

int main(int argc, char** argv) {
  if (argc == 3 && std::string(argv[1]) == "samples") {
    Samples(argv[2]);
    return 0;
  }
  if (argc == 2 && std::string(argv[1]) == "sizes") {
    Sizes();
    return 0;
  }
  if (argc == 2 && (std::string(argv[1]) == "confirm" ||
                    std::string(argv[1]) == "baseline")) {
    Confirm(std::string(argv[1]) == "baseline");
    return 0;
  }
  const bool focus = argc == 2 && std::string(argv[1]) == "focus";
  std::map<std::string, Row> by_condition;
  std::map<std::string, Row> by_look;
  std::map<std::string, Row> by_pitch;
  std::map<std::string, Row> by_outline;
  int n = 0;
  int wrong = 0;
  for (int style = 1; style <= 7; ++style) {
    for (const int32_t pitch : {kUnit / 4, kUnit / 3, kUnit / 2}) {
      for (const int32_t dark : {800, 900, 1050}) {
        for (const bool finders : {false, true}) {
          if (focus && (dark != 1050 || finders)) {
            continue;
          }
          for (int outline = 0; outline < 3; ++outline) {
            for (const bool page : {false, true}) {
              for (const char* condition : kConditions) {
                const int p = n++ % 3;
                quail::encoder::EncodeOptions eo;
                eo.ecc = kLevels.at(static_cast<std::size_t>(p));
                const auto payload = quail::test::CorpusPayload(p);
                const auto code =
                    quail::encoder::EncodeText(payload, eo).value();
                auto o = Outline(outline);
                o.pattern = {.style = static_cast<PatternStyle>(style),
                             .pitch = pitch,
                             .light = 120,
                             .dark = dark,
                             .patterned_finders = finders};
                quail::geometry::Geometry g;
                if (!quail::geometry::BuildGeometry(code, o, g)) {
                  std::printf("refused\n");
                  continue;
                }
                Gray image = Render(g, page && outline != 0);
                quail::test::Remap(image, 30, 225);
                std::mt19937_64 rng(
                    quail::test::SeedOf(std::to_string(n) + condition));
                Degrade(image, condition, rng);
                const bool zx = quail::test::ZxingReads(image, payload);
                const bool plain =
                    quail::test::QuailReads(image, payload, false);
                const bool second =
                    quail::test::QuailReads(image, payload, true);
                wrong += QuailWrong(image, payload) ? 1 : 0;
                const std::string name =
                    kStyleNames.at(static_cast<std::size_t>(style));
                const std::string look =
                    " / dark " + std::to_string(dark) +
                    (finders ? " / finders patterned" : " / finders solid");
                for (auto* row :
                     {&by_look[name + look],
                      &by_pitch[name + " / pitch " +
                                std::to_string((pitch * 1000) / kUnit) +
                                " thousandths"],
                      &by_condition[name + " / " + condition + " / pitch " +
                                    std::to_string((pitch * 1000) / kUnit)],
                      &by_outline[name + " / " +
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
  }
  std::printf("Pattern styles (ADR 0029), wrong payloads: %d\n", wrong);
  Print("Style / dark coverage / finders", by_look);
  Print("Style / pitch", by_pitch);
  Print("Style / outline", by_outline);
  if (focus) {
    Print("Style / condition / pitch", by_condition);
  }
  return 0;
}
