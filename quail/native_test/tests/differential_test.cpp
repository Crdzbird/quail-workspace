/* SPDX-License-Identifier: Apache-2.0 */
#include <gtest/gtest.h>

#include <cstdio>

#include "encoder/encoder.h"
#include "encoder/segmenter.h"
#include "encoder/segments.h"
#include "encoder/utf8.h"
#include "qrcodegen.hpp"
#include "test_support.h"

namespace quail::encoder {
namespace {

using qrcodegen::QrSegment;

const QrSegment::Mode& NayukiMode(Mode mode) {
  switch (mode) {
    case Mode::kNumeric:
      return QrSegment::Mode::NUMERIC;
    case Mode::kAlphanumeric:
      return QrSegment::Mode::ALPHANUMERIC;
    case Mode::kKanji:
      return QrSegment::Mode::KANJI;
    case Mode::kEci:
      return QrSegment::Mode::ECI;
    case Mode::kByte:
      return QrSegment::Mode::BYTE;
  }
  return QrSegment::Mode::BYTE;
}

std::vector<QrSegment> ToNayuki(const std::vector<Segment>& segments) {
  std::vector<QrSegment> out;
  for (const Segment& s : segments) {
    std::vector<bool> bits;
    for (std::size_t i = 0; i < s.bits.size(); ++i) {
      bits.push_back(s.bits[i]);
    }
    out.emplace_back(NayukiMode(s.mode), s.num_chars, bits);
  }
  return out;
}

bool SameModules(const QrCode& ours, const qrcodegen::QrCode& theirs) {
  if (ours.size != theirs.getSize()) {
    return false;
  }
  for (int y = 0; y < ours.size; ++y) {
    for (int x = 0; x < ours.size; ++x) {
      const bool dark =
          ours.modules[static_cast<std::size_t>((y * ours.size) + x)] != 0;
      if (dark != theirs.getModule(x, y)) {
        return false;
      }
    }
  }
  return true;
}

TEST(Differential, MatchesNayukiForSameSegmentsVersionAndMask) {
  std::mt19937_64 rng(test::Seed(0x5155414CULL));
  const int iterations = test::Iterations(20000);
  int auto_agree = 0;
  for (int i = 0; i < iterations; ++i) {
    const auto kind = static_cast<test::PayloadKind>(rng() % 6);
    const int length = 1 + static_cast<int>(rng() % 300);
    const auto payload = test::RandomPayload(rng, kind, length);
    const auto ecc = static_cast<EccLevel>(rng() % 4);
    const int min_version = 1 + static_cast<int>(rng() % 40);
    const int mask = static_cast<int>(rng() % 8);
    std::vector<CodePoint> points;
    ASSERT_TRUE(DecodeUtf8(payload, points) ||
                kind == test::PayloadKind::kBinary);
    std::vector<Segment> segments;
    if (kind == test::PayloadKind::kBinary) {
      segments.push_back(MakeBytes(payload));
    } else {
      segments = SegmentOptimally(payload, points, min_version);
    }
    const EncodeOptions options{ecc,  min_version, 40,
                                mask, true,        EciPolicy::kNever};
    const auto ours = EncodeSegments(segments, options);
    try {
      const auto theirs = qrcodegen::QrCode::encodeSegments(
          ToNayuki(segments), static_cast<qrcodegen::QrCode::Ecc>(ecc),
          min_version, 40, mask, true);
      ASSERT_TRUE(ours.ok()) << "iteration " << i;
      ASSERT_EQ(ours.value().version, theirs.getVersion()) << "iteration " << i;
      ASSERT_TRUE(SameModules(ours.value(), theirs)) << "iteration " << i;
      const auto automatic = EncodeSegments(
          segments, EncodeOptions{ecc, min_version, 40, kAutoMask, true,
                                  EciPolicy::kNever});
      const auto nayuki_auto = qrcodegen::QrCode::encodeSegments(
          ToNayuki(segments), static_cast<qrcodegen::QrCode::Ecc>(ecc),
          min_version, 40, -1, true);
      auto_agree += automatic.value().mask == nayuki_auto.getMask() ? 1 : 0;
    } catch (const qrcodegen::data_too_long&) {
      ASSERT_FALSE(ours.ok()) << "iteration " << i;
      ASSERT_EQ(ours.error().code, ErrorCode::kCapacityExceeded);
    }
  }
  std::printf("automatic mask agreement with Nayuki: %d of %d\n", auto_agree,
              iterations);
}

}
}
