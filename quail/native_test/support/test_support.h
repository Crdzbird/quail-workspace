/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_NATIVE_TEST_SUPPORT_H_
#define QUAIL_NATIVE_TEST_SUPPORT_H_

#include <cstdint>
#include <random>
#include <string>
#include <vector>

#include "encoder/types.h"
#include "raster/rasterizer.h"

namespace quail::test {

/// What an independent decoder read from a rendered symbol.
struct Decoded {
  bool ok = false;
  std::vector<uint8_t> bytes;
  std::string ec_level;
  std::string version;
};

/// Renders `code` as gray8 with `scale` pixels per module and a 4-module
/// quiet zone, then decodes it with the vendored zxing-cpp reader.
Decoded DecodeWithZxing(const encoder::QrCode& code, int scale = 2);

/// Decodes a rendered raster with zxing-cpp (not assuming a pure image).
Decoded DecodeRaster(const raster::Raster& image);

/// The payload families used by property and differential tests.
enum class PayloadKind : uint8_t {
  kNumeric,
  kAlphanumeric,
  kAscii,
  kMixed,
  kUnicode,
  kBinary,
};

/// A random payload of `kind` with `length` characters (bytes for binary).
std::vector<uint8_t> RandomPayload(std::mt19937_64& rng, PayloadKind kind,
                                   int length);

/// Number of iterations for randomized tests: QUAIL_ITERATIONS if set,
/// otherwise `fallback`.
int Iterations(int fallback);

/// Random seed for randomized tests: QUAIL_SEED if set, otherwise
/// `fallback`.
uint64_t Seed(uint64_t fallback);

/// Converts a string literal to bytes.
std::vector<uint8_t> Bytes(const std::string& text);

}

#endif
