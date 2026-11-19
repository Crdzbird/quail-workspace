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

int ChooseMask(Matrix& matrix, EccLevel ecc, int forced) {
  if (forced != kAutoMask) {
    return forced;
  }
  int best = 0;
  int best_score = 0;
  for (int mask = 0; mask < 8; ++mask) {
    matrix.ApplyMask(mask);
    matrix.DrawFormat(ecc, mask);
    const int score = Penalty(matrix);
    if (mask == 0 || score < best_score) {
      best = mask;
      best_score = score;
    }
    matrix.ApplyMask(mask);
  }
  return best;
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

}

std::vector<uint8_t> DataCodewords(std::span<const Segment> segments,
                                   int version, EccLevel ecc) {
  std::vector<bool> bits;
  for (const Segment& segment : segments) {
    AppendBits(static_cast<uint32_t>(segment.mode), 4, bits);
    AppendBits(static_cast<uint32_t>(segment.num_chars),
               CharCountBits(segment.mode, version), bits);
    bits.insert(bits.end(), segment.bits.begin(), segment.bits.end());
  }
  const auto capacity =
      static_cast<std::size_t>(NumDataCodewords(ecc, version)) * 8;
  const std::size_t terminator =
      std::min<std::size_t>(4, capacity - bits.size());
  AppendBits(0, static_cast<int>(terminator), bits);
  AppendBits(0, static_cast<int>((8 - (bits.size() % 8)) % 8), bits);
  for (uint32_t pad = 0xEC; bits.size() < capacity; pad ^= 0xECU ^ 0x11U) {
    AppendBits(pad, 8, bits);
  }
  std::vector<uint8_t> result(bits.size() / 8, 0);
  for (std::size_t i = 0; i < bits.size(); ++i) {
    if (bits[i]) {
      result[i / 8] |= static_cast<uint8_t>(1U << (7U - (i % 8)));
    }
  }
  return result;
}

std::vector<uint8_t> InterleavedCodewords(std::span<const uint8_t> data,
                                          int version, EccLevel ecc) {
  const auto blocks = static_cast<std::size_t>(NumBlocks(ecc, version));
  const auto ecc_len =
      static_cast<std::size_t>(EccCodewordsPerBlock(ecc, version));
  const auto raw = static_cast<std::size_t>(NumRawDataModules(version) / 8);
  const std::size_t short_blocks = blocks - (raw % blocks);
  const std::size_t short_data = (raw / blocks) - ecc_len;
  const std::vector<uint8_t> generator =
      GeneratorPolynomial(static_cast<int>(ecc_len));
  std::vector<std::vector<uint8_t>> data_blocks;
  std::vector<std::vector<uint8_t>> ecc_blocks;
  std::size_t offset = 0;
  for (std::size_t i = 0; i < blocks; ++i) {
    const std::size_t length = short_data + (i < short_blocks ? 0 : 1);
    data_blocks.emplace_back(data.begin() + static_cast<long>(offset),
                             data.begin() + static_cast<long>(offset + length));
    ecc_blocks.push_back(Remainder(data_blocks.back(), generator));
    offset += length;
  }
  std::vector<uint8_t> result;
  result.reserve(raw);
  for (std::size_t column = 0; column <= short_data; ++column) {
    for (const std::vector<uint8_t>& block : data_blocks) {
      if (column < block.size()) {
        result.push_back(block[column]);
      }
    }
  }
  for (std::size_t column = 0; column < ecc_len; ++column) {
    for (const std::vector<uint8_t>& block : ecc_blocks) {
      result.push_back(block[column]);
    }
  }
  return result;
}

Result<QrCode> EncodePlans(const std::array<std::vector<Segment>, 3>& plans,
                           const EncodeOptions& options) {
  if (!ValidOptions(options)) {
    return Result<QrCode>(Failure(ErrorCode::kInvalidArgument));
  }
  const bool empty = std::all_of(
      plans.front().begin(), plans.front().end(), [](const Segment& s) {
        return s.mode == Mode::kEci || s.num_chars == 0;
      });
  if (empty) {
    return Result<QrCode>(Failure(ErrorCode::kEmptyPayload));
  }
  for (int version = options.min_version; version <= options.max_version;
       ++version) {
    const std::vector<Segment>& plan = plans.at(Group(version));
    const int bits = SegmentsBitLength(plan, version);
    if (bits < 0 || bits > NumDataCodewords(options.ecc, version) * 8) {
      continue;
    }
    EccLevel ecc = options.ecc;
    for (int level = static_cast<int>(ecc) + 1; options.boost_ecc && level <= 3;
         ++level) {
      const auto stronger = static_cast<EccLevel>(level);
      if (bits <= NumDataCodewords(stronger, version) * 8) {
        ecc = stronger;
      }
    }
    return Result<QrCode>(Build(plan, version, ecc, options.mask));
  }
  const int last = options.max_version;
  const int required = SegmentsBitLength(plans.at(Group(last)), last);
  return Result<QrCode>(EncodeError{
      .code = ErrorCode::kCapacityExceeded,
      .required_bits = required,
      .capacity_bits = NumDataCodewords(options.ecc, last) * 8,
  });
}

Result<QrCode> EncodeSegments(std::span<const Segment> segments,
                              const EncodeOptions& options) {
  const std::vector<Segment> plan(segments.begin(), segments.end());
  return EncodePlans({plan, plan, plan}, options);
}

Result<QrCode> EncodeBinary(std::span<const uint8_t> data,
                            const EncodeOptions& options) {
  const std::vector<Segment> plan = {MakeBytes(data)};
  return EncodePlans({plan, plan, plan}, options);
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
  std::array<std::vector<Segment>, 3> plans;
  for (std::size_t group = 0; group < plans.size(); ++group) {
    if (eci) {
      plans.at(group).push_back(MakeEci(kUtf8Eci));
    }
    std::vector<Segment> segments =
        SegmentOptimally(utf8, points, kGroupVersion.at(group));
    plans.at(group).insert(plans.at(group).end(), segments.begin(),
                           segments.end());
  }
  return EncodePlans(plans, options);
}

}
