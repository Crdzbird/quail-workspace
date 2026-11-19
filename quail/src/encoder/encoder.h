/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_ENCODER_ENCODER_H_
#define QUAIL_ENCODER_ENCODER_H_

#include <array>
#include <cstdint>
#include <span>
#include <vector>

#include "types.h"

namespace quail::encoder {

/// Encodes UTF-8 text with optimal segmentation (ADR 0005). Fails with
/// kInvalidUtf8 on malformed input, kEmptyPayload when there is no data and
/// kCapacityExceeded when nothing in the version range fits.
Result<QrCode> EncodeText(std::span<const uint8_t> utf8,
                          const EncodeOptions& options);

/// Encodes arbitrary bytes as a single byte segment without ECI.
Result<QrCode> EncodeBinary(std::span<const uint8_t> data,
                            const EncodeOptions& options);

/// Encodes caller-built segments unchanged.
Result<QrCode> EncodeSegments(std::span<const Segment> segments,
                              const EncodeOptions& options);

/// Encodes the plan for each version group (index 0: versions 1-9, 1: 10-26,
/// 2: 27-40), choosing the smallest fitting version.
Result<QrCode> EncodePlans(const std::array<std::vector<Segment>, 3>& plans,
                           const EncodeOptions& options);

/// Data codewords for `segments` at `version` and `ecc`, with terminator and
/// pad codewords, before error correction.
std::vector<uint8_t> DataCodewords(std::span<const Segment> segments,
                                   int version, EccLevel ecc);

/// Data plus error correction codewords, split into blocks and interleaved.
std::vector<uint8_t> InterleavedCodewords(std::span<const uint8_t> data,
                                          int version, EccLevel ecc);

}

#endif
