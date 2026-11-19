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
enum qr_abi_version_parts { QR_ABI_MAJOR = 0, QR_ABI_MINOR = 2 };

/// Status codes returned by every fallible function.
enum qr_status_code {
  QR_OK = 0,
  QR_ERR_INVALID_ARGUMENT = 1,
  QR_ERR_BUFFER_TOO_SMALL = 2,
  QR_ERR_NOT_FOUND = 3,
  QR_ERR_INTERNAL = 4,
  QR_ERR_UNSUPPORTED = 5,
  QR_ERR_CAPACITY_EXCEEDED = 6,
  QR_ERR_INVALID_UTF8 = 7,
  QR_ERR_EMPTY_PAYLOAD = 8,
};

/// Options for qr_encode. Set struct_size to sizeof(qr_encode_options).
typedef struct qr_encode_options {
  /// Size of this struct in bytes, for versioning.
  uint32_t struct_size;
  /// Error correction level: 0 L, 1 M, 2 Q, 3 H.
  int32_t ecc;
  /// Smallest version to consider, 1 to 40.
  int32_t min_version;
  /// Largest version to consider, 1 to 40.
  int32_t max_version;
  /// Forced mask 0 to 7, or -1 to choose by penalty.
  int32_t mask;
  /// 1 to raise the level while the chosen version still fits.
  int32_t boost_ecc;
  /// ECI 26 header for text: 0 when non-ASCII, 1 always, 2 never.
  int32_t eci;
  /// 1 to encode data as one byte segment without ECI, 0 for UTF-8 text.
  int32_t binary;
} qr_encode_options;

/// Facts about an encoded symbol or a failed encode.
/// Set struct_size to sizeof(qr_encode_info).
typedef struct qr_encode_info {
  /// Size of this struct in bytes, for versioning.
  uint32_t struct_size;
  /// Version 1 to 40, on success.
  int32_t version;
  /// Level used after any boost, 0 L to 3 H, on success.
  int32_t ecc;
  /// Mask pattern 0 to 7, on success.
  int32_t mask;
  /// Side length in modules; also set on QR_ERR_BUFFER_TOO_SMALL.
  int32_t size;
  /// Bits the payload needs at max_version, on QR_ERR_CAPACITY_EXCEEDED.
  int32_t required_bits;
  /// Data bits available at max_version, on QR_ERR_CAPACITY_EXCEEDED.
  int32_t capacity_bits;
} qr_encode_info;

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

/// Encodes length bytes of data (UTF-8 text unless options->binary is 1)
/// into modules, one byte per module (1 dark, 0 light), row-major, size *
/// size bytes. Fills info on success and on the errors noted in its fields.
/// The caller owns every buffer; modules_capacity of 31329 (177 * 177) is
/// always enough. Deterministic and thread-safe.
QR_API int32_t qr_encode(const uint8_t* data, int32_t length,
                         const qr_encode_options* options, uint8_t* modules,
                         int32_t modules_capacity, qr_encode_info* info);

#ifdef __cplusplus
}
#endif

#endif
