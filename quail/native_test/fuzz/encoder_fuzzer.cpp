/* SPDX-License-Identifier: Apache-2.0 */
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <span>

#include "encoder/encoder.h"
#include "encoder/segments.h"
#include "encoder/tables.h"

namespace {

using quail::encoder::EccLevel;
using quail::encoder::EciPolicy;
using quail::encoder::EncodeOptions;
using quail::encoder::QrCode;
using quail::encoder::Result;

void Check(const Result<QrCode>& result, const EncodeOptions& options) {
  if (!result.ok()) {
    return;
  }
  const QrCode& code = result.value();
  const bool valid =
      code.version >= options.min_version &&
      code.version <= options.max_version && code.mask >= 0 && code.mask <= 7 &&
      code.size == quail::encoder::SymbolSize(code.version) &&
      code.modules.size() == static_cast<std::size_t>(code.size * code.size) &&
      (options.mask < 0 || code.mask == options.mask);
  if (!valid) {
    std::abort();
  }
}

}

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, std::size_t size) {
  if (size < 4) {
    return 0;
  }
  EncodeOptions options;
  options.ecc = static_cast<EccLevel>(data[0] % 4);
  options.min_version = 1 + (data[1] % 40);
  options.max_version = 1 + (data[2] % 40);
  options.mask = (data[3] % 9) - 1;
  options.boost_ecc = (data[0] & 0x10U) != 0;
  options.eci = static_cast<EciPolicy>((data[0] >> 5U) % 3);
  const std::span<const uint8_t> payload(data + 4, size - 4);
  Check(quail::encoder::EncodeText(payload, options), options);
  Check(quail::encoder::EncodeBinary(payload, options), options);
  quail::encoder::Segment kanji;
  if (quail::encoder::MakeKanji(payload, kanji)) {
    const std::vector<quail::encoder::Segment> segments = {kanji};
    Check(quail::encoder::EncodeSegments(segments, options), options);
  }
  return 0;
}
