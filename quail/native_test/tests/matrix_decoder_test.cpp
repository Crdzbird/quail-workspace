/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/matrix_decoder.h"

#include <gtest/gtest.h>

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <random>
#include <string>
#include <vector>

#include "encoder/encoder.h"
#include "encoder/tables.h"
#include "reader/payload_parser.h"
#include "roles/roles.h"
#include "solver/logo_solver.h"
#include "test_support.h"

namespace quail::test {
namespace {

encoder::QrCode Fill(std::mt19937_64& rng, int version, encoder::EccLevel ecc,
                     PayloadKind kind, std::vector<uint8_t>& payload) {
  encoder::EncodeOptions o;
  o.ecc = ecc;
  o.min_version = version;
  o.max_version = version;
  o.boost_ecc = false;
  for (int length = 50 * version; length > 0; length -= 1 + length / 5) {
    payload = RandomPayload(rng, kind, length);
    auto r = kind == PayloadKind::kBinary ? encoder::EncodeBinary(payload, o)
                                          : encoder::EncodeText(payload, o);
    if (r.ok()) {
      return r.value();
    }
  }
  return {};
}

TEST(MatrixDecoder, ReadsEveryVersionLevelAndModeWithErrors) {
  std::mt19937_64 rng(Seed(0xDEC0));
  const std::vector<PayloadKind> kinds = {
      PayloadKind::kNumeric, PayloadKind::kAlphanumeric, PayloadKind::kMixed,
      PayloadKind::kUnicode, PayloadKind::kBinary};
  int checked = 0;
  for (int version = 1; version <= 40; ++version) {
    for (int level = 0; level < 4; ++level) {
      const auto ecc = static_cast<encoder::EccLevel>(level);
      const auto kind = kinds[static_cast<std::size_t>(checked) % kinds.size()];
      std::vector<uint8_t> payload;
      auto code = Fill(rng, version, ecc, kind, payload);
      ASSERT_EQ(code.version, version);
      const int budget = encoder::EccCodewordsPerBlock(ecc, version) / 2;
      const auto info = roles::Classify(version);
      std::vector<int> touched;
      while (static_cast<int>(touched.size()) < budget) {
        const auto i = static_cast<std::size_t>(rng() % code.modules.size());
        const int cw = info[i].codeword;
        if (info[i].role != roles::Role::kData || cw < 0 ||
            std::find(touched.begin(), touched.end(), cw) != touched.end()) {
          continue;
        }
        touched.push_back(cw);
        code.modules[i] ^= 1;
      }
      reader::MatrixResult m;
      ASSERT_TRUE(reader::DecodeMatrix(code.modules, code.size, {}, m))
          << version << " " << level;
      EXPECT_EQ(m.version, version);
      EXPECT_EQ(m.ecc, ecc);
      EXPECT_EQ(m.mask, code.mask);
      reader::Payload p;
      ASSERT_TRUE(reader::ParsePayload(m.data, version, p));
      EXPECT_EQ(p.bytes, payload) << version << " " << level;
      std::string text;
      EXPECT_EQ(reader::PayloadText(p, text),
                kind != PayloadKind::kBinary || p.eci < 0);
      ++checked;
    }
  }
  EXPECT_EQ(checked, 160);
}

TEST(MatrixDecoder, ErasuresRecoverAFullBudgetLogo) {
  std::mt19937_64 rng(Seed(0xDEC1));
  int with_hint = 0;
  for (int version = 2; version <= 40; version += 2) {
    std::vector<uint8_t> payload;
    const auto code = Fill(rng, version, encoder::EccLevel::kHigh,
                           PayloadKind::kAscii, payload);
    solver::LogoRequest req;
    req.center_x = code.size * 512;
    req.center_y = code.size * 512;
    req.width = code.size * 1024 / 3;
    req.height = req.width;
    req.budget_numerator = 1;
    req.budget_denominator = 1;
    auto s = solver::SolveLogo(version, code.ecc, req);
    if (s.verdict != solver::LogoVerdict::kFits) {
      req.width = s.max_width;
      req.height = s.max_height;
      s = solver::SolveLogo(version, code.ecc, req);
    }
    ASSERT_EQ(s.excavated.size(), code.modules.size()) << version;
    auto damaged = code.modules;
    for (std::size_t i = 0; i < damaged.size(); ++i) {
      damaged[i] =
          s.excavated[i] != 0 ? static_cast<uint8_t>(rng() % 2) : damaged[i];
    }
    reader::MatrixResult m;
    if (reader::DecodeMatrix(damaged, code.size, s.excavated, m)) {
      reader::Payload p;
      ASSERT_TRUE(reader::ParsePayload(m.data, version, p));
      EXPECT_EQ(p.bytes, payload);
      ++with_hint;
    }
  }
  EXPECT_EQ(with_hint, 20);
}

TEST(MatrixDecoder, RejectsBadInput) {
  reader::MatrixResult m;
  std::vector<uint8_t> modules(21 * 21, 0);
  EXPECT_FALSE(reader::DecodeMatrix(modules, 22, {}, m));
  EXPECT_FALSE(reader::DecodeMatrix(modules, 21, {}, m));
  encoder::EccLevel ecc{};
  int mask = 0;
  EXPECT_TRUE(reader::DecodeFormat(0x5412, ecc, mask));
  EXPECT_EQ(reader::DecodeVersion(0), 0);
  reader::Payload p;
  const std::vector<uint8_t> bad = {0xB0, 0, 0};
  EXPECT_FALSE(reader::ParsePayload(bad, 1, p));
  std::string text;
  p.eci = 20;
  EXPECT_FALSE(reader::PayloadText(p, text));
  p = {};
  p.bytes = {0xE9};
  EXPECT_TRUE(reader::PayloadText(p, text));
  EXPECT_EQ(text, "\xC3\xA9");
}

}
}
