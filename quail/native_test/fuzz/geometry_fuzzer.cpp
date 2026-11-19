/* SPDX-License-Identifier: Apache-2.0 */
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <span>

#include "encoder/encoder.h"
#include "export/pdf_writer.h"
#include "export/svg_writer.h"
#include "geometry/builder.h"
#include "geometry/path_ir.h"
#include "raster/rasterizer.h"

namespace {

using quail::geometry::EyeShape;
using quail::geometry::kUnit;
using quail::geometry::ModuleShape;

quail::geometry::GeometryOptions Options(const uint8_t* d) {
  quail::geometry::GeometryOptions o;
  o.quiet_zone = d[0] % 8;
  o.data.shape = static_cast<ModuleShape>(d[1] % 6);
  o.data.scale = 1 + ((d[2] * kUnit) / 256);
  o.data.radius = (d[3] * (kUnit / 2)) / 255;
  o.timing_as_data = (d[4] & 1U) != 0;
  o.timing = o.data;
  o.finder_frame.shape = static_cast<EyeShape>((d[4] >> 1U) % 5);
  if (o.finder_frame.shape == EyeShape::kDiamond) {
    o.finder_frame.shape = EyeShape::kCircle;
  }
  o.finder_ball.shape = static_cast<EyeShape>((d[4] >> 4U) % 5);
  const int32_t r = (d[5] * ((7 * kUnit) / 2)) / 255;
  o.finder_frame.radii = {r, 0, r, d[5] % 2 == 0 ? r : 0};
  o.finder_ball.radii = {r / 2, r / 2, 0, 0};
  o.alignment_frame.shape =
      d[6] % 2 == 0 ? EyeShape::kCircle : EyeShape::kSquare;
  o.silhouette = static_cast<quail::geometry::Silhouette>(d[6] >> 7U);
  o.decoration_seed = d[7];
  return o;
}

}

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, std::size_t size) {
  if (size < 9) {
    return 0;
  }
  quail::encoder::EncodeOptions eo;
  eo.ecc = static_cast<quail::encoder::EccLevel>(data[8] % 4);
  const auto code = quail::encoder::EncodeBinary(
      std::span<const uint8_t>(data + 9, size - 9), eo);
  if (!code.ok()) {
    return 0;
  }
  quail::geometry::Geometry g;
  if (!quail::geometry::BuildGeometry(code.value(), Options(data), g)) {
    std::abort();
  }
  const auto ir = quail::geometry::SerializeIr(g);
  quail::geometry::Geometry parsed;
  if (!quail::geometry::ParseIr(ir, parsed) ||
      quail::geometry::SerializeIr(parsed) != ir) {
    std::abort();
  }
  (void)quail::exporter::ExportSvg(g, {});
  (void)quail::exporter::ExportPdf(g, {});
  (void)quail::raster::Rasterize(g, 1);
  return 0;
}
