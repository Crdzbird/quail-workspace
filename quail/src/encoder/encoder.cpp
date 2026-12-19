/* SPDX-License-Identifier: Apache-2.0 */
#include "encoder.h"

#include <algorithm>
#include <array>
#include <cstddef>

#include "penalty.h"
#include "reed_solomon.h"
#include "segmenter.h"
#include "segments.h"
#include "symbol_matrix.h"
#include "tables.h"
#include "utf8.h"

namespace quail::encoder {
namespace {

constexpr std::array<int, 3> kGroupVersion = {1, 10, 27};

std::size_t Group(int version) {
  return static_cast<std::size_t>(VersionGroup(version));
}

bool ValidOptions(const EncodeOptions& options) {
  return options.min_version >= kMinVersion &&
         options.max_version <= kMaxVersion &&
         options.min_version <= options.max_version &&
         options.mask >= kAutoMask && options.mask <= 7 &&
         static_cast<int>(options.ecc) <= 3 &&
         static_cast<int>(options.eci) <= 2;
}

EncodeError Failure(ErrorCode code) {
  return EncodeError{.code = code, .required_bits = 0, .capacity_bits = 0};
}

int ChooseMask(const Matrix& matrix, EccLevel ecc, int forced) {
  if (forced != kAutoMask) {
    return forced;
  }
  const std::array<int, 8> scores = MaskPenalties(matrix, ecc);
  return static_cast<int>(std::ranges::min_element(scores) - scores.begin());
}

QrCode Build(std::span<const Segment> segments, int version, EccLevel ecc,
             int forced_mask) {
  const std::vector<uint8_t> data = DataCodewords(segments, version, ecc);
  Matrix matrix(version);
  matrix.PlaceCodewords(InterleavedCodewords(data, version, ecc));
  const int mask = ChooseMask(matrix, ecc, forced_mask);
  matrix.ApplyMask(mask);
  matrix.DrawFormat(ecc, mask);
  return QrCode{
      .version = version,
      .ecc = ecc,
      .mask = mask,
      .size = matrix.size(),
      .modules = matrix.modules(),
  };
}

/// The strongest level that still holds `bits` at `version`.
EccLevel Boosted(EccLevel ecc, int bits, int version) {
  for (int level = 3; level > static_cast<int>(ecc); --level) {
    const auto stronger = static_cast<EccLevel>(level);
    if (bits <= NumDataCodewords(stronger, version) * 8) {
      return stronger;
    }
  }
  return ecc;
}

bool Empty(std::span<const Segment> segments) {
  return std::ranges::all_of(segments, [](const Segment& s) {
    return s.mode == Mode::kEci || s.num_chars == 0;
  });
}

/// Encodes the smallest version that fits. `plan` gives the segments of a
/// version group and is only asked for groups that are tried, in order.
template <typename Plan>
Result<QrCode> EncodeSmallest(const EncodeOptions& options, Plan plan) {
  if (!ValidOptions(options)) {
    return Result<QrCode>(Failure(ErrorCode::kInvalidArgument));
  }
  std::span<const Segment> segments;
  std::size_t planned = 3;
  for (int version = options.min_version; version <= options.max_version;
       ++version) {
    if (Group(version) != planned) {
      planned = Group(version);
      segments = plan(planned);
      if (Empty(segments)) {
        return Result<QrCode>(Failure(ErrorCode::kEmptyPayload));
      }
    }
    const int bits = SegmentsBitLength(segments, version);
    if (bits >= 0 && bits <= NumDataCodewords(options.ecc, version) * 8) {
      const EccLevel ecc =
          options.boost_ecc ? Boosted(options.ecc, bits, version) : options.ecc;
      return Result<QrCode>(Build(segments, version, ecc, options.mask));
    }
  }
  return Result<QrCode>(EncodeError{
      .code = ErrorCode::kCapacityExceeded,
      .required_bits = SegmentsBitLength(segments, options.max_version),
      .capacity_bits = NumDataCodewords(options.ecc, options.max_version) * 8,
  });
}

}

std::vector<uint8_t> DataCodewords(std::span<const Segment> segments,
                                   int version, EccLevel ecc) {
  const auto capacity =
      static_cast<std::size_t>(NumDataCodewords(ecc, version)) * 8;
  BitBuffer bits;
  bits.Reserve(capacity);
  for (const Segment& segment : segments) {
    bits.Append(static_cast<uint32_t>(segment.mode), 4);
    bits.Append(static_cast<uint32_t>(segment.num_chars),
                CharCountBits(segment.mode, version));
    bits.AppendAll(segment.bits);
  }
  bits.Append(
      0, static_cast<int>(std::min<std::size_t>(4, capacity - bits.size())));
  bits.Append(0, static_cast<int>((8 - (bits.size() % 8)) % 8));
  for (uint32_t pad = 0xEC; bits.size() < capacity; pad ^= 0xECU ^ 0x11U) {
    bits.Append(pad, 8);
  }
  return std::move(bits).Release();
}

std::vector<uint8_t> InterleavedCodewords(std::span<const uint8_t> data,
                                          int version, EccLevel ecc) {
  const auto blocks = static_cast<std::size_t>(NumBlocks(ecc, version));
  const auto ecc_len =
      static_cast<std::size_t>(EccCodewordsPerBlock(ecc, version));
  const auto raw = static_cast<std::size_t>(NumRawDataModules(version) / 8);
  const std::size_t short_blocks = blocks - (raw % blocks);
  const std::size_t short_data = (raw / blocks) - ecc_len;
  const BlockDivider divider(GeneratorPolynomial(static_cast<int>(ecc_len)));
  const std::size_t total_data = raw - (blocks * ecc_len);
  std::vector<uint8_t> result(raw);
  std::size_t offset = 0;
  for (std::size_t b = 0; b < blocks; ++b) {
    const std::size_t length = short_data + (b < short_blocks ? 0 : 1);
    const std::span<const uint8_t> block = data.subspan(offset, length);
    for (std::size_t i = 0; i < short_data; ++i) {
      result[(i * blocks) + b] = block[i];
    }
    if (length > short_data) {
      result[(short_data * blocks) + b - short_blocks] = block[short_data];
    }
    const std::vector<uint8_t> ecc_block = divider.Remainder(block);
    for (std::size_t i = 0; i < ecc_len; ++i) {
      result[total_data + (i * blocks) + b] = ecc_block[i];
    }
    offset += length;
  }
  return result;
}

Result<QrCode> EncodePlans(const std::array<std::vector<Segment>, 3>& plans,
                           const EncodeOptions& options) {
  return EncodeSmallest(options,
                        [&](std::size_t group) -> std::span<const Segment> {
                          return plans.at(group);
                        });
}

Result<QrCode> EncodeSegments(std::span<const Segment> segments,
                              const EncodeOptions& options) {
  return EncodeSmallest(options, [&](std::size_t) { return segments; });
}

Result<QrCode> EncodeBinary(std::span<const uint8_t> data,
                            const EncodeOptions& options) {
  const std::array<Segment, 1> plan = {MakeBytes(data)};
  return EncodeSegments(plan, options);
}

Result<QrCode> EncodeText(std::span<const uint8_t> utf8,
                          const EncodeOptions& options) {
  std::vector<CodePoint> points;
  if (!DecodeUtf8(utf8, points)) {
    return Result<QrCode>(Failure(ErrorCode::kInvalidUtf8));
  }
  const bool non_ascii = std::ranges::any_of(
      points, [](const CodePoint& p) { return p.value > 0x7F; });
  const bool eci = options.eci == EciPolicy::kAlways ||
                   (options.eci == EciPolicy::kAuto && non_ascii);
  std::vector<Segment> plan;
  return EncodeSmallest(
      options, [&](std::size_t group) -> std::span<const Segment> {
        plan = SegmentOptimally(utf8, points, kGroupVersion.at(group));
        if (eci) {
          plan.insert(plan.begin(), MakeEci(kUtf8Eci));
        }
        return plan;
      });
}

}
