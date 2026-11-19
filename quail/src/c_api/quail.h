/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_C_API_QUAIL_H_
#define QUAIL_C_API_QUAIL_H_

#include <stdint.h>

#ifdef _WIN32
#define QR_API __declspec(dllexport)
#else
#define QR_API __attribute__((visibility("default")))
#endif

#ifdef __cplusplus
extern "C" {
#endif

/// Major and minor version of the C ABI. qr_abi_version() packs them as
/// (major << 16) | minor. The Dart side refuses a different major version.
enum qr_abi_version_parts { QR_ABI_MAJOR = 0, QR_ABI_MINOR = 1 };

/// Status codes returned by every fallible function.
enum qr_status_code {
  QR_OK = 0,
  QR_ERR_INVALID_ARGUMENT = 1,
  QR_ERR_BUFFER_TOO_SMALL = 2,
  QR_ERR_NOT_FOUND = 3,
  QR_ERR_INTERNAL = 4,
  QR_ERR_UNSUPPORTED = 5,
};

/// Returns the packed ABI version of the loaded library. Never fails.
QR_API uint32_t qr_abi_version(void);

/// Returns 1 when the library was built with the reader, 0 otherwise.
QR_API int32_t qr_has_reader(void);

/// M0 spike. Decodes the first QR code in an 8-bit grayscale image.
/// pixels must hold row_stride * height bytes and row_stride >= width.
/// On QR_OK, writes up to text_capacity bytes of UTF-8 text (no terminator)
/// to text and the full text length to text_length. Returns
/// QR_ERR_BUFFER_TOO_SMALL with text_length set when text_capacity is short.
/// The caller owns every buffer. Thread-safe.
QR_API int32_t qr_spike_decode_gray8(const uint8_t* pixels, int32_t width,
                                     int32_t height, int32_t row_stride,
                                     uint8_t* text, int32_t text_capacity,
                                     int32_t* text_length);

#ifdef __cplusplus
}
#endif

#endif
