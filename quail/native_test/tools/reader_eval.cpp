/* SPDX-License-Identifier: Apache-2.0 */
#include <algorithm>
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <map>
#include <string>
#include <vector>

#include "c_api/quail.h"
#include "corpus.h"
#include "read_support.h"
#include "style_catalog.h"

namespace {

using quail::test::CorpusEntry;
using quail::test::Gray;
using quail::test::ReadSymbol;

struct Preset {
  const char* name;
  bool cheap_first;
  bool second_chance;
};

struct Outcome {
  bool decoded = false;
  bool wrong = false;
  double micros = 0;
};

qr_read_options Options(bool cheap, bool second) {
  auto o = quail::test::DefaultReadOptions();
  o.max_symbols = 4;
  o.second_chance = second ? 1 : 0;
  if (cheap) {
    o.try_harder = 0;
    o.try_rotate = 0;
    o.try_invert = 0;
  }
  return o;
}

Outcome Run(const Gray& g, const CorpusEntry& e, const Preset& p) {
  const auto frame = quail::test::FrameOf(g.pixels, g.width, g.height, g.width);
  std::vector<ReadSymbol> out;
  const auto start = std::chrono::steady_clock::now();
  auto options = Options(p.cheap_first, false);
  options.return_errors = p.cheap_first ? 1 : 0;
  quail::test::ReadFrame(frame, options, out);
  const bool detected_only =
      !out.empty() &&
      std::all_of(out.begin(), out.end(),
                  [](const ReadSymbol& s) { return s.error != 0; });
  if (p.cheap_first && (out.empty() || detected_only)) {
    quail::test::ReadFrame(frame, Options(false, p.second_chance), out);
  }
  const auto end = std::chrono::steady_clock::now();
  Outcome o;
  o.micros = std::chrono::duration<double, std::micro>(end - start).count();
  const auto payload = quail::test::CorpusPayload(e.payload);
  for (const ReadSymbol& s : out) {
    if (s.error != 0) {
      continue;
    }
    if (!e.has_code || s.bytes != payload) {
      o.wrong = true;
    }
    if (e.has_code && s.bytes == payload) {
      o.decoded = true;
    }
  }
  return o;
}

double Percentile(std::vector<double> v, int q) {
  std::sort(v.begin(), v.end());
  return v.empty() ? 0 : v[(v.size() - 1) * static_cast<std::size_t>(q) / 100];
}

}

int main() {
  const auto entries = quail::test::CorpusEntries();
  const auto styles = quail::test::StyleCatalog();
  const std::vector<Preset> presets = {{"fast", true, false},
                                       {"thorough", false, false},
                                       {"balanced+second", true, true}};
  std::vector<Gray> images;
  images.reserve(entries.size());
  for (const auto& e : entries) {
    images.push_back(quail::test::RenderEntry(e));
  }
  std::printf(
      "| Preset | Decoded | Wrong | False positives | p50 us | p95 us |\n");
  std::printf("|---|---|---|---|---|---|\n");
  std::map<std::string, std::pair<int, int>> by_degrade;
  std::map<std::string, std::pair<int, int>> by_eyes;
  std::map<std::string, std::pair<int, int>> by_modules;
  std::vector<std::string> clean_failures;
  for (const Preset& p : presets) {
    int codes = 0;
    int decoded = 0;
    int wrong = 0;
    int false_positive = 0;
    std::vector<double> times;
    for (std::size_t i = 0; i < entries.size(); ++i) {
      const auto& e = entries[i];
      const Outcome o = Run(images[i], e, p);
      times.push_back(o.micros);
      wrong += (o.wrong && e.has_code) ? 1 : 0;
      false_positive += (o.wrong && !e.has_code) ? 1 : 0;
      if (!e.has_code) {
        continue;
      }
      ++codes;
      decoded += o.decoded ? 1 : 0;
      if (std::string(p.name) != "balanced+second") {
        continue;
      }
      auto& d = by_degrade[quail::test::DegradeName(e.degrade)];
      d.first += o.decoded ? 1 : 0;
      d.second += 1;
      const std::string name = styles[e.style].name;
      auto& eye = by_eyes[name.substr(name.find('+') + 1)];
      eye.first += o.decoded ? 1 : 0;
      eye.second += 1;
      auto& mod = by_modules[name.substr(0, name.find('+'))];
      mod.first += o.decoded ? 1 : 0;
      mod.second += 1;
      if (!o.decoded) {
        clean_failures.push_back(e.id);
      }
    }
    std::printf("| %s | %d/%d | %d | %d | %.0f | %.0f |\n", p.name, decoded,
                codes, wrong, false_positive, Percentile(times, 50),
                Percentile(times, 95));
  }
  std::printf("\n| Degradation (balanced+second) | Decoded |\n|---|---|\n");
  for (const auto& [name, v] : by_degrade) {
    std::printf("| %s | %d/%d |\n", name.c_str(), v.first, v.second);
  }
  std::printf("\n| Eyes and extras (balanced+second) | Decoded |\n|---|---|\n");
  for (const auto& [name, v] : by_eyes) {
    std::printf("| %s | %d/%d |\n", name.c_str(), v.first, v.second);
  }
  std::printf("\n| Modules (balanced+second) | Decoded |\n|---|---|\n");
  for (const auto& [name, v] : by_modules) {
    std::printf("| %s | %d/%d |\n", name.c_str(), v.first, v.second);
  }
  std::printf("\nFailures (balanced+second): %zu\n", clean_failures.size());
  for (const auto& id : clean_failures) {
    std::printf("- %s\n", id.c_str());
  }
  return 0;
}
