/* SPDX-License-Identifier: Apache-2.0 */
#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <string>

#include "analyzer/analyzer.h"
#include "analyzer/patterns.h"
#include "analyzer_suite.h"
#include "geometry/builder.h"
#include "raster/rasterizer.h"

namespace {

using quail::analyzer::Check;

int kRenderPixels = 4;

int Diagonals(const quail::test::SuiteCase& c,
              const quail::geometry::Geometry& g) {
  const auto image = quail::raster::Rasterize(g, 8);
  const int off = ((g.width / 1024) - c.code.size) / 2;
  const int far = c.code.size - 4;
  int worst = 0;
  for (const auto& p : {std::array<int, 2>{3, 3}, std::array<int, 2>{far, 3},
                        std::array<int, 2>{3, far}}) {
    for (const int dy : {1, -1}) {
      worst = std::max(worst, quail::analyzer::FinderDeviation(
                                  image, ((off + p[0]) * 8) + 4,
                                  ((off + p[1]) * 8) + 4, 1, dy));
    }
  }
  return worst;
}

void Contrast(uint64_t seed, int count) {
  constexpr std::array<double, 7> kRatios = {1.5, 2.0, 2.5, 3.0, 3.5, 4.5, 7.0};
  std::array<std::array<int, 2>, kRatios.size()> reads{};
  for (int i = 0; i < count; ++i) {
    const auto c = quail::test::MakeEnvelopeCase(seed, i);
    quail::geometry::Geometry g;
    quail::geometry::BuildGeometry(c.code, c.options, g);
    for (std::size_t k = 0; k < kRatios.size(); ++k) {
      const uint8_t ink = quail::test::InkForContrast(kRatios.at(k));
      for (const bool capture : {false, true}) {
        const auto image =
            quail::test::RenderCase(c, g, kRenderPixels, capture, ink);
        reads.at(k).at(capture ? 1 : 0) +=
            quail::test::ZxingReads(image, c.payload) ? 1 : 0;
      }
    }
  }
  std::printf(
      "| Contrast | Ink level | Clean | Capture |\n|---|---|---|---|\n");
  for (std::size_t k = 0; k < kRatios.size(); ++k) {
    std::printf("| %.1f | %d | %d/%d | %d/%d |\n", kRatios.at(k),
                quail::test::InkForContrast(kRatios.at(k)), reads.at(k)[0],
                count, reads.at(k)[1], count);
  }
}

void Header() {
  std::printf(
      "id,version,ecc,data,scale,frame,ball,aframe,aball,timing_data,quiet,"
      "silhouette,logo,dark_page,"
      "codewords,finders,timing,alignment,format,quiet_zone,ink,wrong,hidden,"
      "logo_fit,frame_r,ball_r,zxing_clean,zxing,quail,quail_second\n");
}

void Row(const quail::test::SuiteCase& c) {
  quail::geometry::Geometry g;
  if (!quail::geometry::BuildGeometry(c.code, c.options, g)) {
    std::fprintf(stderr, "%s: geometry refused\n", c.id.c_str());
    return;
  }
  quail::analyzer::Measurements m;
  if (!quail::analyzer::Measure(c.code, c.options.hidden, g, m)) {
    std::fprintf(stderr, "%s: measure refused\n", c.id.c_str());
    return;
  }
  const auto clean = quail::test::RenderCase(c, g, kRenderPixels, false);
  const auto captured = quail::test::RenderCase(c, g, kRenderPixels, true);
  const auto& o = c.options;
  std::printf("%s,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d", c.id.c_str(),
              c.code.version, static_cast<int>(c.code.ecc),
              static_cast<int>(o.data.shape), o.data.scale,
              static_cast<int>(o.finder_frame.shape),
              static_cast<int>(o.finder_ball.shape),
              static_cast<int>(o.alignment_frame.shape),
              static_cast<int>(o.alignment_ball.shape),
              o.timing_as_data ? 1 : 0, o.quiet_zone,
              static_cast<int>(o.silhouette.kind), c.logo, c.dark_page ? 1 : 0);
  for (const int32_t v : m.values) {
    std::printf(",%d", v);
  }
  std::printf(",%d,%d,%d,%d,%d,%d,%d,%d,%d\n", m.wrong_modules,
              m.hidden_modules, static_cast<int>(c.logo_fit),
              *std::ranges::max_element(o.finder_frame.radii),
              *std::ranges::max_element(o.finder_ball.radii),
              quail::test::ZxingReads(clean, c.payload) ? 1 : 0,
              quail::test::ZxingReads(captured, c.payload) ? 1 : 0,
              quail::test::QuailReads(captured, c.payload, false) ? 1 : 0,
              quail::test::QuailReads(captured, c.payload, true) ? 1 : 0);
}

}

int main(int argc, char** argv) {
  if (argc < 3) {
    std::fprintf(stderr, "usage: analyzer_eval <seed> <count>\n");
    return 2;
  }
  const uint64_t seed = std::strtoull(argv[1], nullptr, 10);
  const int count = std::atoi(argv[2]);
  Header();
  const std::string mode = argc > 3 ? argv[3] : "";
  if (argc > 4) {
    kRenderPixels = std::atoi(argv[4]);
  }
  const bool baseline = mode == "baseline";
  if (mode == "contrast") {
    Contrast(seed, count);
    return 0;
  }
  for (int i = 0; i < count; ++i) {
    auto c = mode == "envelope" ? quail::test::MakeEnvelopeCase(seed, i)
                                : quail::test::MakeCase(seed, i);
    if (baseline) {
      c.id = "plain-" + c.id;
      c.options = {};
      c.logo = 0;
    }
    Row(c);
  }
  return 0;
}
