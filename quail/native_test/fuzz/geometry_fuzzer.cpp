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
  auto& shape = o.silhouette;
  shape.kind = static_cast<quail::geometry::SilhouetteKind>((d[6] >> 1U) % 5);
  shape.fit = static_cast<quail::geometry::SilhouetteFit>((d[6] >> 4U) & 1U);
  shape.param = shape.kind == quail::geometry::SilhouetteKind::kSquircle
                    ? 4 + (2 * ((d[7] >> 4U) % 3))
                    : (d[7] * 1000) / 255;
  if (shape.kind == quail::geometry::SilhouetteKind::kPolygon) {
    const int n = 3 + (d[7] % 14);
    for (int i = 0; i < 2 * n; ++i) {
      shape.points.push_back(
          static_cast<int32_t>((static_cast<uint32_t>(d[i % 8]) * 257U) +
                               static_cast<uint32_t>(i * 977)) %
          65537);
    }
  }
  if (shape.kind != quail::geometry::SilhouetteKind::kRoundedSquare &&
      shape.kind != quail::geometry::SilhouetteKind::kSquircle) {
    shape.param = 0;
  }
  o.outer_padding = (d[6] >> 5U) % 4;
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
  const auto options = Options(data);
  if (!quail::geometry::BuildGeometry(code.value(), options, g)) {
    if (options.silhouette.kind != quail::geometry::SilhouetteKind::kPolygon) {
      std::abort();
    }
    return 0;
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
