/* SPDX-License-Identifier: Apache-2.0 */
#include <algorithm>
#include <chrono>
#include <cstdio>
#include <random>
#include <vector>

#include "encoder/encoder.h"

namespace {

using quail::encoder::EccLevel;
using quail::encoder::EncodeOptions;

void Run(const char* name, const std::vector<uint8_t>& payload,
         EncodeOptions options, int runs) {
  std::vector<double> micros;
  micros.reserve(static_cast<std::size_t>(runs));
  int version = 0;
  for (int i = 0; i < runs; ++i) {
    const auto start = std::chrono::steady_clock::now();
    const auto result = quail::encoder::EncodeBinary(payload, options);
    const auto end = std::chrono::steady_clock::now();
    version = result.ok() ? result.value().version : -1;
    micros.push_back(
        std::chrono::duration<double, std::micro>(end - start).count());
  }
  std::ranges::sort(micros);
  const auto at = [&](double q) {
    return micros[static_cast<std::size_t>(q * (micros.size() - 1))];
  };
  std::printf("%-28s version %2d  runs %5d  p50 %8.1f us  p95 %8.1f us\n", name,
              version, runs, at(0.50), at(0.95));
}

}

int main() {
  std::mt19937_64 rng(42);
  const auto bytes = [&](int n) {
    std::vector<uint8_t> out(static_cast<std::size_t>(n));
    for (auto& b : out) {
      b = static_cast<uint8_t>(rng());
    }
    return out;
  };
  EncodeOptions small;
  small.ecc = EccLevel::kMedium;
  Run("1-M short URL (auto mask)", bytes(14), small, 5000);
  EncodeOptions v10;
  v10.ecc = EccLevel::kHigh;
  v10.min_version = 10;
  v10.max_version = 10;
  v10.boost_ecc = false;
  Run("10-H full (auto mask)", bytes(119), v10, 5000);
  v10.mask = 3;
  Run("10-H full (forced mask)", bytes(119), v10, 5000);
  EncodeOptions v40;
  v40.ecc = EccLevel::kLow;
  v40.min_version = 40;
  v40.boost_ecc = false;
  Run("40-L full (auto mask)", bytes(2953), v40, 500);
  v40.mask = 3;
  Run("40-L full (forced mask)", bytes(2953), v40, 500);
  return 0;
}
