/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_EXPORT_SVG_WRITER_H_
#define QUAIL_EXPORT_SVG_WRITER_H_

#include <cstdint>
#include <string>

#include "export/export_style.h"
#include "geometry/path.h"

namespace quail::exporter {

/// Options of the SVG exporter.
struct SvgOptions {
  ExportStyle style;
  /// Width attribute in pixels; 0 omits width and height (scales to fit).
  int32_t width_px = 0;
  /// Accessible name, written as `<title>` and `aria-label` (R12).
  std::string title;
  /// Longer description, written as `<desc>`.
  std::string description;
};

/// Writes `geometry` as a self-contained SVG 1.1 document: integer
/// coordinates in a viewBox of 1024 units per module, one `<path>` per fill
/// colour, even-odd fill, no scripts, styles or external references (R7,
/// R11). Deterministic.
std::string ExportSvg(const geometry::Geometry& geometry,
                      const SvgOptions& options);

}

#endif
