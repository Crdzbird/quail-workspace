/* SPDX-License-Identifier: Apache-2.0 */
/* Decode rates of bar and chain modules (ADR 0025) by width: versions 2
   to 20 at levels M and H, square eyes, four capture conditions, read by
   zxing-cpp and the quail reader without the second chance. */
#include <array>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <random>
#include <string>
#include <vector>

#include "analyzer_suite.h"
#include "corpus.h"
#include "degrade.h"
#include "encoder/encoder.h"
#include "geometry/builder.h"
#include "raster/rasterizer.h"
#include "read_support.h"

namespace {

using quail::geometry::kUnit;
using quail::geometry::ModuleShape;
using quail::test::Gray;

constexpr std::array<const char*, 4> kConditions = {"clean", "blur1", "noise",
                                                    "perspective"};

struct ShapeCase {
  const char* name;
  ModuleShape shape;
};

constexpr std::array<ShapeCase, 4> kShapes = {{
    {"bars horizontal", ModuleShape::kBarsHorizontal},
    {"bars vertical", ModuleShape::kBarsVertical},
    {"chain", ModuleShape::kChain},
    {"chain full", ModuleShape::kChainFull},
}};

Gray Perspective(const Gray& g) {
  const double w = g.width;
  const double h = g.height;
  const std::array<double, 8> image = {0, 0, w, 0, w, h, 0, h};
  const std::array<double, 8> tilted = {0.10 * w, 0.08 * h, 0.90 * w, 0.02 * h,
                                        0.96 * w, 0.98 * h, 0.04 * w, 0.90 * h};
  return quail::test::Warp(g, quail::test::HomographyFromQuads(tilted, image),
                           g.width, g.height, 128);
}

}

int main() {
  std::printf("| Shape | scale (tenths) | zxing-cpp | quail | images |\n");
  std::printf("|---|---|---|---|---|\n");
  for (const auto& sc : kShapes) {
    for (const int tenth : {4, 5, 6, 7, 8, 9, 10}) {
      int zx = 0;
      int quail = 0;
      int n = 0;
      for (const int version : {2, 5, 10, 20}) {
        for (const auto ecc : {quail::encoder::EccLevel::kMedium,
                               quail::encoder::EccLevel::kHigh}) {
          quail::encoder::EncodeOptions eo;
          eo.ecc = ecc;
          eo.min_version = version;
          const auto payload = quail::test::CorpusPayload(0);
          const auto code = quail::encoder::EncodeText(payload, eo).value();
          quail::geometry::GeometryOptions o;
          o.data = {.shape = sc.shape,
                    .scale = (kUnit * tenth) / 10,
                    .radius = (kUnit * tenth) / 20};
          quail::geometry::Geometry g;
          quail::geometry::BuildGeometry(code, o, g);
          for (const char* condition : kConditions) {
            Gray image = quail::test::WithMargin(
                quail::test::FromRaster(quail::raster::Rasterize(g, 4)), 16);
            quail::test::Remap(image, 30, 225);
            std::mt19937_64 rng(
                quail::test::SeedOf(sc.name + std::to_string(n)));
            const std::string c = condition;
            if (c == "blur1") {
              quail::test::BoxBlur(image, 1);
            } else if (c == "noise") {
              quail::test::AddNoise(image, 60, rng);
            } else if (c == "perspective") {
              image = Perspective(image);
            }
            zx += quail::test::ZxingReads(image, payload) ? 1 : 0;
            quail += quail::test::QuailReads(image, payload, false) ? 1 : 0;
            ++n;
          }
        }
      }
      std::printf("| %s | %d | %d | %d | %d |\n", sc.name, tenth, zx, quail, n);
    }
  }
  return 0;
}
