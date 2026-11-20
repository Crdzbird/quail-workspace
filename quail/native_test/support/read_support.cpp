/* SPDX-License-Identifier: Apache-2.0 */
#include "read_support.h"

#include <cstddef>
#include <cstdint>
#include <string>
#include <utility>
#include <vector>

namespace quail::test {
namespace {

class Cursor {
 public:
  Cursor(const uint8_t* data, std::size_t size) : data_(data), size_(size) {}
  uint32_t U32() {
    uint32_t v = 0;
    for (uint32_t i = 0; i < 4 && at_ < size_; ++i) {
      v |= static_cast<uint32_t>(data_[at_++]) << (8U * i);
    }
    return v;
  }
  int32_t I32() { return static_cast<int32_t>(U32()); }
  std::vector<uint8_t> Bytes() {
    const uint32_t n = U32();
    std::vector<uint8_t> out;
    for (uint32_t i = 0; i < n && at_ < size_; ++i) {
      out.push_back(data_[at_++]);
    }
    return out;
  }
  std::string Text() {
    const auto b = Bytes();
    return {b.begin(), b.end()};
  }
  [[nodiscard]] bool Done() const { return at_ == size_; }

 private:
  const uint8_t* data_;
  std::size_t size_;
  std::size_t at_ = 0;
};

}

Gray Render(const encoder::QrCode& code, int scale, int quiet) {
  Gray g;
  g.width = (code.size + (2 * quiet)) * scale;
  g.height = g.width;
  g.pixels.assign(static_cast<std::size_t>(g.width * g.height), 255);
  for (int y = 0; y < code.size; ++y) {
    for (int x = 0; x < code.size; ++x) {
      if (code.modules[static_cast<std::size_t>((y * code.size) + x)] == 0) {
        continue;
      }
      for (int dy = 0; dy < scale; ++dy) {
        for (int dx = 0; dx < scale; ++dx) {
          const int px = ((x + quiet) * scale) + dx;
          const int py = ((y + quiet) * scale) + dy;
          g.pixels[static_cast<std::size_t>((py * g.width) + px)] = 0;
        }
      }
    }
  }
  return g;
}

void Paste(const Gray& image, Gray& canvas, int x, int y) {
  for (int row = 0; row < image.height; ++row) {
    for (int col = 0; col < image.width; ++col) {
      canvas.pixels[static_cast<std::size_t>(((y + row) * canvas.width) + x +
                                             col)] =
          image.pixels[static_cast<std::size_t>((row * image.width) + col)];
    }
  }
}

qr_read_options DefaultReadOptions() {
  qr_read_options o{};
  o.struct_size = sizeof(qr_read_options);
  o.formats = 1;
  o.try_harder = 1;
  o.try_rotate = 1;
  o.try_invert = 1;
  o.try_downscale = 1;
  o.downscale_threshold = 500;
  o.downscale_factor = 3;
  o.max_symbols = 1;
  o.second_chance = 0;
  return o;
}

qr_frame FrameOf(const std::vector<uint8_t>& pixels, int width, int height,
                 int stride, int format) {
  qr_frame f{};
  f.struct_size = sizeof(qr_frame);
  f.pixels = pixels.data();
  f.length = static_cast<int64_t>(pixels.size());
  f.width = width;
  f.height = height;
  f.row_stride = stride;
  f.format = format;
  return f;
}

int32_t ReadFrame(const qr_frame& frame, const qr_read_options& options,
                  std::vector<ReadSymbol>& out) {
  out.clear();
  qr_buffer* buffer = nullptr;
  const int32_t status = qr_read(&frame, &options, &buffer);
  if (status != QR_OK) {
    return status;
  }
  Cursor c(qr_buffer_data(buffer),
           static_cast<std::size_t>(qr_buffer_size(buffer)));
  if (c.U32() != 0x31525251U) {
    qr_buffer_free(buffer);
    return QR_ERR_INTERNAL;
  }
  const uint32_t count = c.U32();
  for (uint32_t i = 0; i < count; ++i) {
    ReadSymbol s;
    s.error = c.I32();
    s.version = c.I32();
    s.ecc = c.I32();
    s.mask = c.I32();
    s.uec = c.I32();
    s.orientation = c.I32();
    s.flags = c.U32();
    s.content_type = c.I32();
    s.sequence_size = c.I32();
    s.sequence_index = c.I32();
    for (int k = 0; k < 8; ++k) {
      s.corners.push_back(c.I32());
    }
    s.format = c.Text();
    s.symbology = c.Text();
    s.sequence_id = c.Text();
    s.text = c.Text();
    s.bytes = c.Bytes();
    s.bytes_eci = c.Bytes();
    s.error_message = c.Text();
    out.push_back(std::move(s));
  }
  const bool done = c.Done();
  qr_buffer_free(buffer);
  return done ? QR_OK : QR_ERR_INTERNAL;
}

}
