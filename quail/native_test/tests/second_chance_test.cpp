/* SPDX-License-Identifier: Apache-2.0 */
#include <gtest/gtest.h>

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "c_api/quail.h"
#include "corpus.h"
#include "read_support.h"
#include "style_catalog.h"

namespace quail::test {
namespace {

struct Tally {
  int primary = 0;
  int second = 0;
  int wrong = 0;
  int flagged = 0;
};

Tally ReadAll(const std::vector<CorpusEntry>& entries) {
  Tally t;
  for (const auto& e : entries) {
    const Gray g = RenderEntry(e);
    const auto frame = FrameOf(g.pixels, g.width, g.height, g.width);
    for (const bool second : {false, true}) {
      auto o = DefaultReadOptions();
      o.max_symbols = 4;
      o.second_chance = second ? 1 : 0;
      std::vector<ReadSymbol> out;
      EXPECT_EQ(ReadFrame(frame, o, out), QR_OK);
      bool ok = false;
      for (const auto& s : out) {
        const bool match = e.has_code && s.bytes == CorpusPayload(e.payload);
        t.wrong += match ? 0 : 1;
        ok = ok || match;
        t.flagged += second && (s.flags & 16U) != 0 ? 1 : 0;
      }
      (second ? t.second : t.primary) += ok ? 1 : 0;
    }
  }
  return t;
}

TEST(SecondChance, ReadsStyledEyesThePrimaryDecoderMisses) {
  std::vector<CorpusEntry> styled;
  for (const auto& e : CorpusEntries()) {
    const auto name = StyleCatalog().at(e.has_code ? e.style : 0).name;
    if (e.has_code &&
        (e.degrade == Degrade::kClean || e.degrade == Degrade::kSmall ||
         e.degrade == Degrade::kPerspective) &&
        (name.find("diamond-ball") != std::string::npos ||
         name.find("eyes-circle") != std::string::npos ||
         name.find("as-data") != std::string::npos)) {
      styled.push_back(e);
    }
  }
  const Tally t = ReadAll(styled);
  EXPECT_EQ(t.wrong, 0);
  EXPECT_GT(t.second, t.primary);
  EXPECT_GE(t.second * 100, static_cast<int>(styled.size()) * 95);
  EXPECT_GT(t.flagged, 0);
}

TEST(SecondChance, NeverReadsCodeFreeImages) {
  std::vector<CorpusEntry> negatives;
  for (const auto& e : CorpusEntries()) {
    if (!e.has_code) {
      negatives.push_back(e);
    }
  }
  const Tally t = ReadAll(negatives);
  EXPECT_EQ(t.wrong, 0);
  EXPECT_EQ(t.second, 0);
}

TEST(SecondChance, RejectsAnOversizedHint) {
  const std::vector<uint8_t> pixels(64 * 64, 255);
  auto o = DefaultReadOptions();
  o.second_chance = 1;
  o.hint_hidden_length = 40000;
  std::vector<ReadSymbol> out;
  EXPECT_EQ(ReadFrame(FrameOf(pixels, 64, 64, 64), o, out),
            QR_ERR_INVALID_ARGUMENT);
  o.hint_hidden_length = 4;
  EXPECT_EQ(ReadFrame(FrameOf(pixels, 64, 64, 64), o, out),
            QR_ERR_INVALID_ARGUMENT);
}

}
}
