/* SPDX-License-Identifier: Apache-2.0 */
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <random>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "c_api/quail.h"
#include "encoder/encoder.h"
#include "export/pdf_writer.h"
#include "export/svg_writer.h"
#include "geometry/builder.h"
#include "geometry/path_ir.h"
#include "raster/rasterizer.h"
#include "style_catalog.h"

/// Prints one digest per case of what the core computes: symbols, path IR,
/// SVG, PDF, raster and analysis. Two versions of the core that print the
/// same text behave the same: run it before and after a change and diff.
namespace {

namespace enc = quail::encoder;
namespace geo = quail::geometry;

class Digest {
 public:
  void Add(std::span<const uint8_t> bytes) {
    for (const uint8_t b : bytes) {
      h_ = (h_ ^ b) * 1099511628211ULL;
    }
    h_ = (h_ ^ bytes.size()) * 1099511628211ULL;
  }
  void Add(std::string_view text) {
    Add(std::span(reinterpret_cast<const uint8_t*>(text.data()), text.size()));
  }
  [[nodiscard]] unsigned long long value() const { return h_; }

 private:
  uint64_t h_ = 14695981039346656037ULL;
};

std::vector<uint8_t> RandomText(std::mt19937_64& rng, std::size_t length) {
  static constexpr std::string_view kAlphabets[] = {
      "0123456789", "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 $%*+-./:",
      "abcdefghijklmnopqrstuvwxyz0123456789ABC:/?=&"};
  std::vector<uint8_t> out;
  while (out.size() < length) {
    const std::string_view a = kAlphabets[rng() % 3];
    for (std::size_t i = rng() % 24; i > 0 && out.size() < length; --i) {
      out.push_back(static_cast<uint8_t>(a[rng() % a.size()]));
    }
    if (rng() % 16 == 0 && out.size() + 3 <= length) {
      out.insert(out.end(), {0xE2, 0x82, 0xAC});
    }
  }
  return out;
}

void Encodes() {
  std::mt19937_64 rng(2026);
  for (int version = 1; version <= 40; ++version) {
    Digest d;
    for (int i = 0; i < 64; ++i) {
      enc::EncodeOptions o;
      o.ecc = static_cast<enc::EccLevel>(rng() % 4);
      o.min_version = version;
      o.boost_ecc = rng() % 2 == 0;
      o.mask = rng() % 4 == 0 ? static_cast<int>(rng() % 8) : enc::kAutoMask;
      const std::size_t length =
          1 + (rng() % static_cast<std::size_t>(version * version * 2));
      const auto text = RandomText(rng, length);
      const auto code = rng() % 4 == 0 ? enc::EncodeBinary(text, o)
                                       : enc::EncodeText(text, o);
      if (!code.ok()) {
        d.Add("error");
        continue;
      }
      const enc::QrCode& q = code.value();
      const uint8_t facts[] = {static_cast<uint8_t>(q.version),
                               static_cast<uint8_t>(q.ecc),
                               static_cast<uint8_t>(q.mask)};
      d.Add(facts);
      d.Add(q.modules);
    }
    std::printf("encode v%d %016llx\n", version, d.value());
  }
}

std::vector<quail::test::NamedStyle> Styles() {
  auto styles = quail::test::StyleCatalog();
  for (auto& s : quail::test::SilhouetteCatalog()) {
    styles.push_back(std::move(s));
  }
  for (int p = 1; p <= 7; ++p) {
    for (const bool circle : {false, true}) {
      quail::test::NamedStyle s{.name = "pattern-" + std::to_string(p) +
                                        (circle ? "-circle" : "")};
      s.options.pattern.style = static_cast<geo::PatternStyle>(p);
      s.options.pattern.pitch = circle ? 700 : geo::kUnit;
      s.options.pattern.light = 250;
      s.options.pattern.dark = 1000;
      s.options.palette_size = circle ? 5 : 0;
      if (circle) {
        s.options.silhouette.kind = geo::SilhouetteKind::kCircle;
        s.options.silhouette.fit = geo::SilhouetteFit::kSeamless;
      }
      styles.push_back(std::move(s));
    }
  }
  return styles;
}

void Analyze(const enc::QrCode& code, const std::vector<uint8_t>& ir,
             Digest& d) {
  qr_analysis a{};
  a.struct_size = sizeof a;
  const int32_t status = qr_analyze(
      code.version, static_cast<int32_t>(code.ecc), code.modules.data(),
      nullptr, ir.data(), static_cast<int64_t>(ir.size()), &a);
  d.Add("status " + std::to_string(status));
  d.Add(std::span(reinterpret_cast<const uint8_t*>(&a), sizeof a));
}

void Geometries() {
  std::mt19937_64 rng(7);
  for (const auto& s : Styles()) {
    Digest ir_digest;
    Digest svg;
    Digest pdf;
    Digest raster;
    Digest analysis;
    for (const int version : {1, 7, 14, 25}) {
      enc::EncodeOptions o;
      o.min_version = version;
      o.ecc = enc::EccLevel::kQuartile;
      const auto code =
          enc::EncodeText(RandomText(rng, static_cast<std::size_t>(version)), o)
              .value();
      geo::Geometry g;
      if (!geo::BuildGeometry(code, s.options, g)) {
        ir_digest.Add("rejected");
        continue;
      }
      const auto ir = geo::SerializeIr(g);
      ir_digest.Add(ir);
      svg.Add(quail::exporter::ExportSvg(g, {}));
      pdf.Add(quail::exporter::ExportPdf(g, {}));
      for (const int ppm : {1, 3, 8}) {
        raster.Add(quail::raster::Rasterize(g, ppm).gray);
      }
      Analyze(code, ir, analysis);
    }
    std::printf(
        "style %s ir %016llx svg %016llx pdf %016llx raster %016llx "
        "analysis %016llx\n",
        s.name.c_str(), ir_digest.value(), svg.value(), pdf.value(),
        raster.value(), analysis.value());
  }
}

}

int main() {
  Encodes();
  Geometries();
  return 0;
}
