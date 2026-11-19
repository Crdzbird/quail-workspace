/* SPDX-License-Identifier: Apache-2.0 */
#ifndef QUAIL_NATIVE_TEST_READ_SUPPORT_H_
#define QUAIL_NATIVE_TEST_READ_SUPPORT_H_

#include <cstdint>
#include <string>
#include <vector>

#include "c_api/quail.h"
#include "encoder/types.h"

namespace quail::test {

/// One symbol parsed from a qr_read result buffer.
struct ReadSymbol {
  int32_t error = 0;
  int32_t version = 0;
  int32_t ecc = 0;
  int32_t mask = 0;
  int32_t uec = 0;
  int32_t orientation = 0;
  uint32_t flags = 0;
  int32_t content_type = 0;
  int32_t sequence_size = 0;
  int32_t sequence_index = 0;
  std::vector<int32_t> corners;
  std::string format;
  std::string symbology;
  std::string sequence_id;
  std::string text;
  std::vector<uint8_t> bytes;
  std::vector<uint8_t> bytes_eci;
  std::string error_message;
};

/// A gray8 image.
struct Gray {
  int width = 0;
  int height = 0;
  std::vector<uint8_t> pixels;
};

/// Renders `code` black on white with `scale` pixels per module and a
/// `quiet`-module quiet zone.
Gray Render(const encoder::QrCode& code, int scale, int quiet = 4);

/// Copies `image` into a white canvas of `width` by `height` at (x, y).
void Paste(const Gray& image, Gray& canvas, int x, int y);

/// Default options with every field set and struct_size filled in.
qr_read_options DefaultReadOptions();

/// A frame over `pixels` (gray8 unless `format` says otherwise).
qr_frame FrameOf(const std::vector<uint8_t>& pixels, int width, int height,
                 int stride, int format = 0);

/// Calls qr_read and parses the result into `out`. Returns the status.
int32_t ReadFrame(const qr_frame& frame, const qr_read_options& options,
                  std::vector<ReadSymbol>& out);

}

#endif
