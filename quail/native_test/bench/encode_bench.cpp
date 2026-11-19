/* SPDX-License-Identifier: Apache-2.0 */
#include <algorithm>
#include <chrono>
#include <cstdio>
#include <random>
#include <ratio>
#include <tuple>
#include <vector>

#include "encoder/encoder.h"
#include "export/svg_writer.h"
#include "geometry/builder.h"
#include "geometry/path_ir.h"

namespace {

using quail::encoder::EccLevel;
using quail::encoder::EncodeOptions;

void Run(const char* name, const std::vector<uint8_t>& payload,
         EncodeOptions options, int runs) {
  std::vector<double> micros;
  micros.reserve(static_cast<std::size_t>(runs));
  int version = 0;
  for (int i = 0; i < runs; ++i) {
    const auto start = std::chrono::steady_clock::now();
    const auto result = quail::encoder::EncodeBinary(payload, options);
    const auto end = std::chrono::steady_clock::now();
    version = result.ok() ? result.value().version : -1;
    micros.push_back(
        std::chrono::duration<double, std::micro>(end - start).count());
  }
  std::ranges::sort(micros);
  const auto at = [&](double q) {
    return micros[static_cast<std::size_t>(q * (micros.size() - 1))];
  };
  std::printf("%-28s version %2d  runs %5d  p50 %8.1f us  p95 %8.1f us\n", name,
              version, runs, at(0.50), at(0.95));
}

}

void RunGeometry(const char* name, const quail::encoder::QrCode& code,
                 const quail::geometry::GeometryOptions& options, int runs) {
  std::vector<double> micros;
  std::size_t ir_size = 0;
  std::size_t svg_size = 0;
  for (int i = 0; i < runs; ++i) {
    const auto start = std::chrono::steady_clock::now();
    quail::geometry::Geometry g;
    quail::geometry::BuildGeometry(code, options, g);
    ir_size = quail::geometry::SerializeIr(g).size();
    const auto end = std::chrono::steady_clock::now();
    micros.push_back(
        std::chrono::duration<double, std::micro>(end - start).count());
    svg_size = quail::exporter::ExportSvg(g, {}).size();
  }
  std::ranges::sort(micros);
  std::printf(
      "%-28s version %2d  runs %5d  p50 %8.1f us  p95 %8.1f us  IR %zu B  SVG "
      "%zu B\n",
      name, code.version, runs, micros[micros.size() / 2],
      micros[(micros.size() * 95) / 100], ir_size, svg_size);
}

int main() {
  std::mt19937_64 rng(42);
  const auto bytes = [&](int n) {
    std::vector<uint8_t> out(static_cast<std::size_t>(n));
    for (auto& b : out) {
      b = static_cast<uint8_t>(rng());
    }
    return out;
  };
  EncodeOptions small;
  small.ecc = EccLevel::kMedium;
  Run("1-M short URL (auto mask)", bytes(14), small, 5000);
  EncodeOptions v10;
  v10.ecc = EccLevel::kHigh;
  v10.min_version = 10;
  v10.max_version = 10;
  v10.boost_ecc = false;
  Run("10-H full (auto mask)", bytes(119), v10, 5000);
  v10.mask = 3;
  Run("10-H full (forced mask)", bytes(119), v10, 5000);
  EncodeOptions v40;
  v40.ecc = EccLevel::kLow;
  v40.min_version = 40;
  v40.boost_ecc = false;
  Run("40-L full (auto mask)", bytes(2953), v40, 500);
  v40.mask = 3;
  Run("40-L full (forced mask)", bytes(2953), v40, 500);
  quail::geometry::GeometryOptions squares;
  quail::geometry::GeometryOptions dots;
  dots.data.shape = quail::geometry::ModuleShape::kCircle;
  quail::geometry::GeometryOptions liquid;
  liquid.data.shape = quail::geometry::ModuleShape::kLiquid;
  liquid.data.radius = quail::geometry::kUnit / 2;
  for (const auto& [ecc, n, v] : {std::tuple{EccLevel::kHigh, 119, 10},
                                  std::tuple{EccLevel::kLow, 2953, 40}}) {
    EncodeOptions o;
    o.ecc = ecc;
    o.min_version = v;
    o.boost_ecc = false;
    const auto code = quail::encoder::EncodeBinary(bytes(n), o).value();
    RunGeometry("geometry squares", code, squares, 500);
    RunGeometry("geometry circles", code, dots, 500);
    RunGeometry("geometry liquid", code, liquid, 500);
  }
  return 0;
}
