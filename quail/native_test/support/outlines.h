/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_NATIVE_TEST_SUPPORT_OUTLINES_H_
#define QUAIL_NATIVE_TEST_SUPPORT_OUTLINES_H_

#include <cstdint>
#include <string>
#include <vector>

namespace quail::test {

/// The vertices (x, y pairs, 0 to 65536) of a preset outline: "heart",
/// "star", "shield", "speech-bubble" or "hexagon", or a test figure of ADR
/// 0025: "rabbit", "person", "bottle" or "state". The same numbers are
/// the presets of `QrSilhouette` in Dart.
std::vector<int32_t> OutlinePoints(const std::string& name);

/// Seeded random star-shaped outlines around the centre, standing for any
/// custom outline (ADR 0021).
std::vector<int32_t> RandomOutline(uint32_t seed, int vertices);

}

#endif
