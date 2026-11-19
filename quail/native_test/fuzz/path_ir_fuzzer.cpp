/* SPDX-License-Identifier: Apache-2.0 */
#include <cstddef>
#include <cstdint>
#include <span>

#include "export/pdf_writer.h"
#include "export/svg_writer.h"
#include "geometry/path_ir.h"
#include "raster/rasterizer.h"

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, std::size_t size) {
  quail::geometry::Geometry g;
  if (!quail::geometry::ParseIr(std::span<const uint8_t>(data, size), g)) {
    return 0;
  }
  (void)quail::exporter::ExportSvg(g, {});
  (void)quail::exporter::ExportPdf(g, {});
  (void)quail::raster::Rasterize(g, 1);
  return 0;
}
