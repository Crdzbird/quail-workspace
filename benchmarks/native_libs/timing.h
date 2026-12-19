/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_BENCHMARKS_TIMING_H_
#define QUAIL_BENCHMARKS_TIMING_H_

#include <algorithm>
#include <chrono>
#include <vector>

/// The median time of `body` in microseconds over at least 20 calls and
/// 0.3 seconds.
template <typename Body>
double MedianMicros(Body body) {
  using Clock = std::chrono::steady_clock;
  body();
  std::vector<double> micros;
  const auto until = Clock::now() + std::chrono::milliseconds(300);
  while (micros.size() < 20 || Clock::now() < until) {
    const auto start = Clock::now();
    body();
    micros.push_back(
        std::chrono::duration<double, std::micro>(Clock::now() - start)
            .count());
  }
  std::ranges::nth_element(
      micros, micros.begin() + static_cast<long>(micros.size() / 2));
  return micros[micros.size() / 2];
}

#endif
