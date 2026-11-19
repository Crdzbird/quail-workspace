/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_C_API_QUAIL_BUFFER_H_
#define QUAIL_C_API_QUAIL_BUFFER_H_

#include <cstdint>
#include <new>
#include <span>
#include <utility>
#include <vector>

#include "quail.h"

/// The library-owned byte buffer behind the opaque C handle.
struct qr_buffer {
  std::vector<uint8_t> bytes;
};

namespace quail::c_api {

/// Moves `bytes` into a new buffer and stores it in *out. Returns QR_OK.
int32_t Emit(std::vector<uint8_t>&& bytes, qr_buffer** out);

/// Runs `body` and maps escaping exceptions to status codes, so that no C++
/// exception crosses the C ABI.
template <typename Body>
int32_t Guard(Body&& body) noexcept {
  try {
    return std::forward<Body>(body)();
  } catch (const std::bad_alloc&) {
    return QR_ERR_OUT_OF_MEMORY;
  } catch (...) {
    return QR_ERR_INTERNAL;
  }
}

/// A view of `length` bytes at `data`, or false when the pair is invalid.
bool View(const uint8_t* data, int64_t length, std::span<const uint8_t>& out);

}

#endif
