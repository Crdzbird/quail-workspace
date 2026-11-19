/* SPDX-License-Identifier: Apache-2.0 */
#include <gtest/gtest.h>

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <random>
#include <string>
#include <utility>
#include <vector>

#include "c_api/quail.h"
#include "encoder/encoder.h"
#include "read_support.h"
#include "test_support.h"

namespace quail::test {
namespace {

encoder::QrCode EncodeOrDie(const std::vector<uint8_t>& text, int version,
                            encoder::EccLevel ecc, bool binary = false) {
  encoder::EncodeOptions options;
  options.ecc = ecc;
  options.min_version = version;
  options.max_version = version;
  options.boost_ecc = false;
  auto result = binary ? encoder::EncodeBinary(text, options)
                       : encoder::EncodeText(text, options);
  EXPECT_TRUE(result.ok());
  return result.value();
}

std::vector<ReadSymbol> ReadGray(const Gray& g, qr_read_options options) {
  std::vector<ReadSymbol> out;
  EXPECT_EQ(
      ReadFrame(FrameOf(g.pixels, g.width, g.height, g.width), options, out),
      QR_OK);
  return out;
}

TEST(Reader, RejectsMalformedFramesAndOptions) {
  const std::vector<uint8_t> pixels(64 * 64, 255);
  const auto options = DefaultReadOptions();
  std::vector<ReadSymbol> out;
  qr_buffer* buffer = nullptr;
  EXPECT_EQ(qr_read(nullptr, &options, &buffer), QR_ERR_INVALID_ARGUMENT);
  auto f = FrameOf(pixels, 64, 64, 64);
  EXPECT_EQ(qr_read(&f, nullptr, &buffer), QR_ERR_INVALID_ARGUMENT);
  EXPECT_EQ(qr_read(&f, &options, nullptr), QR_ERR_INVALID_ARGUMENT);
  const auto expect_invalid = [&](qr_frame frame) {
    EXPECT_EQ(ReadFrame(frame, options, out), QR_ERR_INVALID_ARGUMENT);
  };
  auto bad = f;
  bad.struct_size = 4;
  expect_invalid(bad);
  bad = f;
  bad.pixels = nullptr;
  expect_invalid(bad);
  bad = f;
  bad.width = 0;
  expect_invalid(bad);
  bad = f;
  bad.width = 9000;
  bad.row_stride = 9000;
  expect_invalid(bad);
  bad = f;
  bad.row_stride = 63;
  expect_invalid(bad);
  bad = f;
  bad.length = (64 * 63) + 63;
  expect_invalid(bad);
  bad = f;
  bad.format = 1;
  expect_invalid(bad);
  bad = f;
  bad.format = 7;
  expect_invalid(bad);
  bad = f;
  bad.rotation = 45;
  expect_invalid(bad);
  bad = f;
  bad.crop_left = 10;
  bad.crop_width = 60;
  bad.crop_height = 10;
  expect_invalid(bad);
  bad = f;
  bad.crop_width = 10;
  expect_invalid(bad);
  const auto expect_options = [&](qr_read_options o, int32_t status) {
    EXPECT_EQ(ReadFrame(f, o, out), status);
  };
  auto o = options;
  o.struct_size = 4;
  expect_options(o, QR_ERR_INVALID_ARGUMENT);
  o = options;
  o.formats = 0;
  expect_options(o, QR_ERR_INVALID_ARGUMENT);
  o.formats = 256;
  expect_options(o, QR_ERR_INVALID_ARGUMENT);
  o.formats = 2;
  expect_options(o, QR_ERR_UNSUPPORTED);
  o.formats = 4;
  expect_options(o, QR_ERR_UNSUPPORTED);
  o.formats = 8;
  expect_options(o, QR_ERR_FORMAT_NOT_COMPILED);
  o = options;
  o.binarizer = 4;
  expect_options(o, QR_ERR_INVALID_ARGUMENT);
  o = options;
  o.max_symbols = 17;
  expect_options(o, QR_ERR_INVALID_ARGUMENT);
  o.max_symbols = 0;
  expect_options(o, QR_ERR_INVALID_ARGUMENT);
  o = options;
  o.downscale_factor = 1;
  expect_options(o, QR_ERR_INVALID_ARGUMENT);
  o = options;
  o.downscale_threshold = 70000;
  expect_options(o, QR_ERR_INVALID_ARGUMENT);
  EXPECT_EQ(ReadFrame(f, options, out), QR_OK);
  EXPECT_TRUE(out.empty());
}

TEST(Reader, RoundTripsTextAndBinaryAtEveryVersionAndLevel) {
  std::mt19937_64 rng(Seed(0x5EED6));
  const std::vector<PayloadKind> kinds = {
      PayloadKind::kAscii, PayloadKind::kUnicode, PayloadKind::kBinary};
  int checked = 0;
  for (int version = 1; version <= 40; ++version) {
    for (int level = 0; level < 4; ++level) {
      const auto ecc = static_cast<encoder::EccLevel>(level);
      const auto kind = kinds[static_cast<std::size_t>(checked) % kinds.size()];
      const bool binary = kind == PayloadKind::kBinary;
      std::vector<uint8_t> payload;
      encoder::QrCode code;
      for (int length = 40 * version; length > 0; length -= 1 + length / 4) {
        payload = RandomPayload(rng, kind, length);
        encoder::EncodeOptions options;
        options.ecc = ecc;
        options.min_version = version;
        options.max_version = version;
        options.boost_ecc = false;
        auto result = binary ? encoder::EncodeBinary(payload, options)
                             : encoder::EncodeText(payload, options);
        if (result.ok()) {
          code = result.value();
          break;
        }
      }
      ASSERT_EQ(code.version, version);
      const auto symbols = ReadGray(Render(code, 3), DefaultReadOptions());
      ASSERT_EQ(symbols.size(), 1U) << version << " " << level;
      const auto& s = symbols[0];
      EXPECT_EQ(s.bytes, payload) << version << " " << level;
      if (!binary) {
        EXPECT_EQ(s.text, std::string(payload.begin(), payload.end()));
      }
      EXPECT_EQ(s.version, version);
      EXPECT_EQ(s.ecc, level);
      EXPECT_EQ(s.mask, code.mask);
      EXPECT_EQ(s.format, "QR Code");
      EXPECT_EQ(s.symbology.substr(0, 2), "]Q");
      EXPECT_EQ(s.error, 0);
      EXPECT_GE(s.uec, 0);
      ++checked;
    }
  }
  EXPECT_EQ(checked, 160);
}

TEST(Reader, ReadsRgbaAndBgraWithPaddedRows) {
  const auto code = EncodeOrDie(Bytes("https://example.com/rgba"), 3,
                                encoder::EccLevel::kMedium);
  const Gray g = Render(code, 4);
  const int stride = (g.width * 4) + 12;
  for (const int format : {1, 2}) {
    std::vector<uint8_t> rgba(static_cast<std::size_t>(stride * g.height), 7);
    for (int y = 0; y < g.height; ++y) {
      for (int x = 0; x < g.width; ++x) {
        const uint8_t v = g.pixels[static_cast<std::size_t>((y * g.width) + x)];
        const auto at = static_cast<std::size_t>((y * stride) + (x * 4));
        rgba[at] = v;
        rgba[at + 1] = v;
        rgba[at + 2] = v;
        rgba[at + 3] = 255;
      }
    }
    std::vector<ReadSymbol> out;
    ASSERT_EQ(ReadFrame(FrameOf(rgba, g.width, g.height, stride, format),
                        DefaultReadOptions(), out),
              QR_OK);
    ASSERT_EQ(out.size(), 1U);
    EXPECT_EQ(out[0].text, "https://example.com/rgba");
  }
}

TEST(Reader, MapsCornersBackThroughCropAndRotation) {
  const auto code = EncodeOrDie(Bytes("corners"), 2, encoder::EccLevel::kLow);
  const Gray symbol = Render(code, 4, 0);
  Gray canvas{.width = 300, .height = 200, .pixels = {}};
  canvas.pixels.assign(300 * 200, 255);
  Paste(symbol, canvas, 150, 60);
  auto f = FrameOf(canvas.pixels, 300, 200, 300);
  f.crop_left = 120;
  f.crop_top = 30;
  f.crop_width = 160;
  f.crop_height = 150;
  auto options = DefaultReadOptions();
  for (const int rotation : {0, 90, 180, 270}) {
    f.rotation = rotation;
    std::vector<ReadSymbol> out;
    ASSERT_EQ(ReadFrame(f, options, out), QR_OK);
    ASSERT_EQ(out.size(), 1U) << rotation;
    int min_x = 1 << 20;
    int min_y = 1 << 20;
    int max_x = -1;
    int max_y = -1;
    for (int k = 0; k < 4; ++k) {
      min_x = std::min(min_x, out[0].corners[static_cast<std::size_t>(2 * k)]);
      max_x = std::max(max_x, out[0].corners[static_cast<std::size_t>(2 * k)]);
      min_y = std::min(min_y,
                       out[0].corners[static_cast<std::size_t>((2 * k) + 1)]);
      max_y = std::max(max_y,
                       out[0].corners[static_cast<std::size_t>((2 * k) + 1)]);
    }
    EXPECT_NEAR(min_x, 150, 3) << rotation;
    EXPECT_NEAR(min_y, 60, 3) << rotation;
    EXPECT_NEAR(max_x, 150 + symbol.width - 1, 3) << rotation;
    EXPECT_NEAR(max_y, 60 + symbol.height - 1, 3) << rotation;
  }
  f.rotation = 0;
  f.crop_left = 0;
  f.crop_width = 100;
  std::vector<ReadSymbol> out;
  ASSERT_EQ(ReadFrame(f, options, out), QR_OK);
  EXPECT_TRUE(out.empty());
}

TEST(Reader, FindsUpToSixteenCodesInOneFrame) {
  for (const int count : {1, 4, 9, 16}) {
    Gray canvas{.width = 4 * 120, .height = 4 * 120, .pixels = {}};
    canvas.pixels.assign(static_cast<std::size_t>(canvas.width * canvas.height),
                         255);
    for (int i = 0; i < count; ++i) {
      const auto code = EncodeOrDie(Bytes("code " + std::to_string(i)), 1,
                                    encoder::EccLevel::kMedium);
      Paste(Render(code, 4), canvas, (i % 4) * 120, (i / 4) * 120);
    }
    auto options = DefaultReadOptions();
    options.max_symbols = 16;
    const auto symbols = ReadGray(canvas, options);
    EXPECT_EQ(static_cast<int>(symbols.size()), count);
  }
}

TEST(Reader, ReportsInvertedAndMirroredSymbols) {
  const auto code = EncodeOrDie(Bytes("flags"), 2, encoder::EccLevel::kLow);
  Gray g = Render(code, 4);
  for (auto& p : g.pixels) {
    p = static_cast<uint8_t>(255 - p);
  }
  auto symbols = ReadGray(g, DefaultReadOptions());
  ASSERT_EQ(symbols.size(), 1U);
  EXPECT_EQ(symbols[0].flags & 2U, 2U);
  auto options = DefaultReadOptions();
  options.try_invert = 0;
  EXPECT_TRUE(ReadGray(g, options).empty());
  Gray m = Render(code, 4);
  for (int y = 0; y < m.height; ++y) {
    for (int x = 0; x < m.width / 2; ++x) {
      std::swap(
          m.pixels[static_cast<std::size_t>((y * m.width) + x)],
          m.pixels[static_cast<std::size_t>((y * m.width) + m.width - 1 - x)]);
    }
  }
  symbols = ReadGray(m, DefaultReadOptions());
  ASSERT_EQ(symbols.size(), 1U);
  EXPECT_EQ(symbols[0].text, "flags");
  EXPECT_EQ(symbols[0].flags & 1U, 1U);
}

}
}
