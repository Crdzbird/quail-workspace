/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_EXPORT_PDF_WRITER_H_
#define QUAIL_EXPORT_PDF_WRITER_H_

#include <cstdint>
#include <string>
#include <vector>

#include "export/export_style.h"
#include "geometry/path.h"

namespace quail::exporter {

/// Options of the PDF exporter.
struct PdfOptions {
  ExportStyle style;
  /// Size of one module in points (1 to 72).
  int32_t module_points = 8;
  /// Document title (UTF-8), written to the Info dictionary.
  std::string title;
};

/// Writes `geometry` as a one-page vector PDF 1.4: integer path coordinates
/// scaled by one transform, even-odd fills, no compression, no timestamps,
/// so the bytes are identical everywhere. Alpha is ignored. Returns an empty
/// buffer when `module_points` is out of range.
std::vector<uint8_t> ExportPdf(const geometry::Geometry& geometry,
                               const PdfOptions& options);

}

#endif
