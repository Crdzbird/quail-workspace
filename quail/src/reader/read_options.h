/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_READER_READ_OPTIONS_H_
#define QUAIL_READER_READ_OPTIONS_H_

#include <cstdint>
#include <span>

#include "ReaderOptions.h"

namespace quail::reader {

/// Format bits of `ReadOptions::formats` (ADR 0010).
inline constexpr uint32_t kFormatQr = 1U << 0U;
inline constexpr uint32_t kFormatMicroQr = 1U << 1U;
inline constexpr uint32_t kFormatRmqr = 1U << 2U;
inline constexpr uint32_t kFormatLinear = 1U << 3U;
inline constexpr uint32_t kFormatAztec = 1U << 4U;
inline constexpr uint32_t kFormatDataMatrix = 1U << 5U;
inline constexpr uint32_t kFormatMaxiCode = 1U << 6U;
inline constexpr uint32_t kFormatPdf417 = 1U << 7U;
inline constexpr uint32_t kFormatAll = (1U << 8U) - 1U;

/// Outcome of checking options or reading a frame.
enum class Status : uint8_t {
  kOk,
  kInvalidArgument,
  kUnsupported,
  kFormatNotCompiled,
};

/// Largest number of symbols returned for one frame (ADR 0008).
inline constexpr int32_t kMaxSymbols = 16;

/// Reader settings, mapped one to one onto zxing-cpp's ReaderOptions.
struct ReadOptions {
  uint32_t formats = kFormatQr;
  bool try_harder = true;
  bool try_rotate = true;
  bool try_invert = true;
  bool try_downscale = true;
  bool is_pure = false;
  bool return_errors = false;
  int32_t binarizer = 0;
  int32_t downscale_threshold = 500;
  int32_t downscale_factor = 3;
  int32_t max_symbols = 1;
  /// Run the second chance (ADR 0018) when the primary passes decode fewer
  /// than `max_symbols` symbols.
  bool second_chance = false;
  /// Modules the caller knows are hidden (a style hint), one byte per
  /// module of the expected symbol, or empty.
  std::span<const uint8_t> hidden;
};

/// Checks `options` and fills `out`: kInvalidArgument for out-of-range
/// values, kUnsupported for formats deferred to phase 2 (Micro QR, rMQR),
/// kFormatNotCompiled for formats left out of this build.
Status ToZxing(const ReadOptions& options, ZXing::ReaderOptions& out);

}

#endif
