/* SPDX-License-Identifier: Apache-2.0 */
#include "test_support.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <random>
#include <string>
#include <string_view>

#include "ReadBarcode.h"

namespace quail::test {
namespace {

constexpr std::string_view kAlphanumeric =
    "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:";

void AppendUtf8(uint32_t cp, std::vector<uint8_t>& out) {
  if (cp < 0x80) {
    out.push_back(static_cast<uint8_t>(cp));
    return;
  }
  if (cp < 0x800) {
    out.push_back(static_cast<uint8_t>(0xC0 | (cp >> 6U)));
    out.push_back(static_cast<uint8_t>(0x80 | (cp & 0x3FU)));
    return;
  }
  if (cp < 0x10000) {
    out.push_back(static_cast<uint8_t>(0xE0 | (cp >> 12U)));
    out.push_back(static_cast<uint8_t>(0x80 | ((cp >> 6U) & 0x3FU)));
    out.push_back(static_cast<uint8_t>(0x80 | (cp & 0x3FU)));
    return;
  }
  out.push_back(static_cast<uint8_t>(0xF0 | (cp >> 18U)));
  out.push_back(static_cast<uint8_t>(0x80 | ((cp >> 12U) & 0x3FU)));
  out.push_back(static_cast<uint8_t>(0x80 | ((cp >> 6U) & 0x3FU)));
  out.push_back(static_cast<uint8_t>(0x80 | (cp & 0x3FU)));
}

uint32_t RandomCodePoint(std::mt19937_64& rng) {
  constexpr std::array<std::array<uint32_t, 2>, 6> kRanges = {{
      {0x20, 0x7E},
      {0xA0, 0x24F},
      {0x3040, 0x30FF},
      {0x4E00, 0x9FFF},
      {0xAC00, 0xD7A3},
      {0x1F300, 0x1FAFF},
  }};
  const auto& range = kRanges.at(rng() % kRanges.size());
  return range[0] + static_cast<uint32_t>(rng() % (range[1] - range[0] + 1));
}

}

Decoded DecodeWithZxing(const encoder::QrCode& code, int scale) {
  const int quiet = 4;
  const int side = (code.size + (2 * quiet)) * scale;
  std::vector<uint8_t> pixels(static_cast<std::size_t>(side * side), 255);
  for (int y = 0; y < code.size; ++y) {
    for (int x = 0; x < code.size; ++x) {
      if (code.modules[static_cast<std::size_t>((y * code.size) + x)] == 0) {
        continue;
      }
      for (int dy = 0; dy < scale; ++dy) {
        for (int dx = 0; dx < scale; ++dx) {
          const int px = ((x + quiet) * scale) + dx;
          const int py = ((y + quiet) * scale) + dy;
          pixels[static_cast<std::size_t>((py * side) + px)] = 0;
        }
      }
    }
  }
  const ZXing::ImageView image(pixels.data(), side, side,
                               ZXing::ImageFormat::Lum);
  const auto options =
      ZXing::ReaderOptions().formats(ZXing::BarcodeFormat::QRCode).isPure(true);
  const auto barcode = ZXing::ReadBarcode(image, options);
  if (!barcode.isValid()) {
    return {};
  }
  return {true, barcode.bytes(), barcode.ecLevel(), barcode.version()};
}

Decoded DecodeRaster(const raster::Raster& image) {
  const ZXing::ImageView view(image.gray.data(), image.width, image.height,
                              ZXing::ImageFormat::Lum);
  const auto options = ZXing::ReaderOptions()
                           .formats(ZXing::BarcodeFormat::QRCode)
                           .tryHarder(true);
  const auto barcode = ZXing::ReadBarcode(view, options);
  if (!barcode.isValid()) {
    return {};
  }
  return {true, barcode.bytes(), barcode.ecLevel(), barcode.version()};
}

std::vector<uint8_t> RandomPayload(std::mt19937_64& rng, PayloadKind kind,
                                   int length) {
  std::vector<uint8_t> out;
  for (int i = 0; i < length; ++i) {
    switch (kind) {
      case PayloadKind::kNumeric:
        out.push_back(static_cast<uint8_t>('0' + (rng() % 10)));
        break;
      case PayloadKind::kAlphanumeric:
        out.push_back(static_cast<uint8_t>(
            kAlphanumeric.at(rng() % kAlphanumeric.size())));
        break;
      case PayloadKind::kAscii:
        out.push_back(static_cast<uint8_t>(0x20 + (rng() % 95)));
        break;
      case PayloadKind::kMixed: {
        const auto pick = rng() % 3;
        const auto c = pick == 0 ? '0' + (rng() % 10)
                       : pick == 1
                           ? kAlphanumeric.at(rng() % kAlphanumeric.size())
                           : 0x20 + (rng() % 95);
        out.push_back(static_cast<uint8_t>(c));
        break;
      }
      case PayloadKind::kUnicode:
        AppendUtf8(RandomCodePoint(rng), out);
        break;
      case PayloadKind::kBinary:
        out.push_back(static_cast<uint8_t>(rng() & 0xFFU));
        break;
    }
  }
  return out;
}

int Iterations(int fallback) {
  const char* value = std::getenv("QUAIL_ITERATIONS");
  return value == nullptr ? fallback : std::atoi(value);
}

uint64_t Seed(uint64_t fallback) {
  const char* value = std::getenv("QUAIL_SEED");
  return value == nullptr ? fallback : std::strtoull(value, nullptr, 10);
}

std::vector<uint8_t> Bytes(const std::string& text) {
  return {text.begin(), text.end()};
}

}
