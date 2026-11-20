/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_NATIVE_TEST_ANALYZER_SUITE_H_
#define QUAIL_NATIVE_TEST_ANALYZER_SUITE_H_

#include <cstdint>
#include <string>
#include <vector>

#include "analyzer/envelope.h"
#include "encoder/types.h"
#include "geometry/path.h"
#include "geometry/style.h"
#include "read_support.h"

namespace quail::test {

/// One styled code of the analyzer regression suite (ADR 0022). Every case
/// is generated from its seed and index; nothing is stored.
struct SuiteCase {
  std::string id;
  std::vector<uint8_t> payload;
  encoder::QrCode code;
  geometry::GeometryOptions options;
  /// Side in modules of the centred square of data modules hidden under a
  /// stand-in logo, 0 for none.
  int32_t logo = 0;
  /// How the logo fits the error correction budget.
  analyzer::LogoFit logo_fit = analyzer::LogoFit::kNone;
  /// The page around the code (and outside a silhouette) is dark.
  bool dark_page = false;
};

/// Case `index` of the suite seeded with `seed`: random module, timing,
/// finder and alignment shapes, quiet zones 0 to 4, silhouettes, stand-in
/// logos from small to past the error correction capacity, versions 1 to
/// 40 at every level.
SuiteCase MakeCase(uint64_t seed, int index);

/// Case `index` of the suite drawn only from styles inside the safe
/// envelope (rejection sampling over MakeCase).
SuiteCase MakeEnvelopeCase(uint64_t seed, int index);

/// Renders `geometry` of `c` at `ppm` pixels per module with `ink` on paper
/// 225, random artwork in the logo area and the page around it. With
/// `capture` a box blur of radius 1 and noise of 12 levels are added.
Gray RenderCase(const SuiteCase& c, const geometry::Geometry& geometry, int ppm,
                bool capture, uint8_t ink = 30);

/// The gray level that has `ratio` WCAG contrast against paper 225.
uint8_t InkForContrast(double ratio);

/// Whether zxing-cpp reads exactly `payload` from `image`.
bool ZxingReads(const Gray& image, const std::vector<uint8_t>& payload);

/// Whether the quail reader reads exactly `payload` from `image`.
bool QuailReads(const Gray& image, const std::vector<uint8_t>& payload,
                bool second_chance);

}

#endif
