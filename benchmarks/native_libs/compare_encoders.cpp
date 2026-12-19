/* SPDX-License-Identifier: Apache-2.0 */
#include <cstdint>
#include <cstdio>
#include <string>
#include <vector>

#include "encoder/encoder.h"
#include "qrcodegen.hpp"
#include "qrencode.h"
#include "timing.h"

/// Times quail, Nayuki's C++ generator and libqrencode on the same texts at
/// level M, each with its automatic version, segments and mask, and prints a
/// Markdown table. The version each library chose is in brackets.
namespace {

std::string Letters(std::size_t n) {
  std::string out;
  for (std::size_t i = 0; i < n; ++i) {
    out.push_back(static_cast<char>('a' + ((i * 7919) % 26)));
  }
  return out;
}

void Row(const char* name, const std::string& text) {
  namespace enc = quail::encoder;
  const std::vector<uint8_t> utf8(text.begin(), text.end());
  const enc::EncodeOptions options{.ecc = enc::EccLevel::kMedium,
                                   .boost_ecc = false};
  int quail_version = 0;
  const double quail = MedianMicros(
      [&] { quail_version = enc::EncodeText(utf8, options).value().version; });
  int nayuki_version = 0;
  const double nayuki = MedianMicros([&] {
    const auto segments = qrcodegen::QrSegment::makeSegments(text.c_str());
    nayuki_version =
        qrcodegen::QrCode::encodeSegments(
            segments, qrcodegen::QrCode::Ecc::MEDIUM, 1, 40, -1, false)
            .getVersion();
  });
  int fukuchi_version = 0;
  const double fukuchi = MedianMicros([&] {
    QRcode* code =
        QRcode_encodeString(text.c_str(), 0, QR_ECLEVEL_M, QR_MODE_8, 1);
    fukuchi_version = code->version;
    QRcode_free(code);
  });
  std::printf("| %s | %.1f us (%d) | %.1f us (%d) | %.1f us (%d) |\n", name,
              quail, quail_version, nayuki, nayuki_version, fukuchi,
              fukuchi_version);
}

}

int main() {
  std::printf("| Text | quail | Nayuki 1.8.0 | libqrencode 4.1.1 |\n");
  std::printf("|---|---|---|---|\n");
  Row("Link, 33 characters", "https://example.com/menu?table=12");
  Row("Digits and capitals, 60",
      "ORDER 2026-12-19 NO 0123456789 TABLE 12 "
      "PAID 45.50 THANKS OK");
  Row("Letters, 200", Letters(200));
  Row("Letters, 1,000", Letters(1000));
  Row("Letters, 2,300", Letters(2300));
  return 0;
}
