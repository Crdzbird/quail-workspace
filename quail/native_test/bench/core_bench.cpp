/* SPDX-License-Identifier: Apache-2.0 */
#include <algorithm>
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <random>
#include <string>
#include <vector>

#include "c_api/quail.h"

/// Times the core through the C ABI only, so the same file builds against
/// any quail version: `core_bench [milliseconds per case]` prints one CSV
/// line per case with the median and the 95th percentile in microseconds.
namespace {

using Clock = std::chrono::steady_clock;
using Bytes = std::vector<uint8_t>;

int g_budget_ms = 400;

void Fail(const char* what, int32_t status) {
  std::fprintf(stderr, "%s failed: %s\n", what, qr_status_message(status));
  std::exit(1);
}

template <typename Body>
void Time(const std::string& name, Body body) {
  body();
  std::vector<double> micros;
  const auto until = Clock::now() + std::chrono::milliseconds(g_budget_ms);
  while (micros.size() < 20 || Clock::now() < until) {
    const auto start = Clock::now();
    body();
    micros.push_back(
        std::chrono::duration<double, std::micro>(Clock::now() - start)
            .count());
  }
  std::ranges::sort(micros);
  std::printf("%s,%zu,%.2f,%.2f\n", name.c_str(), micros.size(),
              micros[micros.size() / 2], micros[(micros.size() * 95) / 100]);
}

struct Code {
  int32_t version = 0;
  Bytes modules;
};

qr_encode_options EncodeOptions(int32_t ecc, int32_t version) {
  return {
      .struct_size = sizeof(qr_encode_options),
      .ecc = ecc,
      .min_version = version,
      .max_version = 40,
      .mask = -1,
      .boost_ecc = 0,
      .eci = 0,
      .binary = 0,
  };
}

Code Encode(const std::string& text, const qr_encode_options& options) {
  Code out;
  out.modules.resize(177 * 177);
  qr_encode_info info{};
  info.struct_size = sizeof info;
  const int32_t status =
      qr_encode(reinterpret_cast<const uint8_t*>(text.data()),
                static_cast<int32_t>(text.size()), &options, out.modules.data(),
                177 * 177, &info);
  if (status != QR_OK) {
    Fail("encode", status);
  }
  out.version = info.version;
  out.modules.resize(static_cast<std::size_t>(info.size * info.size));
  return out;
}

Bytes Take(qr_buffer* buffer) {
  const uint8_t* data = qr_buffer_data(buffer);
  Bytes out(data, data + qr_buffer_size(buffer));
  qr_buffer_free(buffer);
  return out;
}

qr_geometry_options Style(int32_t shape) {
  qr_geometry_options o{};
  o.struct_size = sizeof o;
  o.quiet_zone = 4;
  o.data = {.shape = shape, .scale = 1024, .radius = 0};
  if (shape == 4 || shape == 5) {
    o.data.radius = 512;
  }
  o.timing_as_data = 1;
  o.timing = {.shape = 0, .scale = 1024, .radius = 0};
  o.pattern_pitch = 1024;
  o.pattern_light = 250;
  o.pattern_dark = 1000;
  return o;
}

qr_buffer* Build(const Code& code, const qr_geometry_options& options) {
  qr_buffer* out = nullptr;
  const int32_t status = qr_geometry_build(
      code.version, code.modules.data(),
      static_cast<int32_t>(code.modules.size()), &options, &out);
  if (status != QR_OK) {
    Fail("geometry", status);
  }
  return out;
}

struct Image {
  int32_t width = 0;
  int32_t height = 0;
  Bytes gray;
};

Image Raster(const Bytes& ir, int32_t pixels) {
  Image out;
  qr_buffer* buffer = nullptr;
  const int32_t status =
      qr_rasterize(ir.data(), static_cast<int64_t>(ir.size()), pixels,
                   &out.width, &out.height, &buffer);
  if (status != QR_OK) {
    Fail("raster", status);
  }
  out.gray = Take(buffer);
  return out;
}

/// `image` in the middle of a 1280 x 720 light-gray frame with noise.
Image Frame(const Image& image, bool noise) {
  Image out{.width = 1280, .height = 720, .gray = Bytes(1280 * 720, 200)};
  const int32_t w = std::min(image.width, out.width);
  const int32_t h = std::min(image.height, out.height);
  const int32_t x0 = (out.width - w) / 2;
  const int32_t y0 = (out.height - h) / 2;
  for (int32_t y = 0; y < h; ++y) {
    for (int32_t x = 0; x < w; ++x) {
      out.gray[static_cast<std::size_t>(((y0 + y) * out.width) + x0 + x)] =
          image.gray[static_cast<std::size_t>((y * image.width) + x)];
    }
  }
  if (noise) {
    std::mt19937 rng(7);
    for (uint8_t& p : out.gray) {
      const int v = p + static_cast<int>(rng() % 41U) - 20;
      p = static_cast<uint8_t>(std::clamp(v, 0, 255));
    }
  }
  return out;
}

qr_frame FrameOf(const Image& image) {
  qr_frame f{};
  f.struct_size = sizeof f;
  f.pixels = image.gray.data();
  f.length = static_cast<int64_t>(image.gray.size());
  f.width = image.width;
  f.height = image.height;
  f.row_stride = image.width;
  return f;
}

qr_read_options ReadOptions(int32_t second_chance) {
  qr_read_options o{};
  o.struct_size = sizeof o;
  o.formats = 1;
  o.try_harder = 1;
  o.try_rotate = 1;
  o.try_invert = 1;
  o.try_downscale = 1;
  o.downscale_threshold = 500;
  o.downscale_factor = 3;
  o.max_symbols = 1;
  o.second_chance = second_chance;
  return o;
}

void Read(const Image& image, const qr_read_options& options) {
  const qr_frame frame = FrameOf(image);
  qr_buffer* out = nullptr;
  const int32_t status = qr_read(&frame, &options, &out);
  if (status != QR_OK) {
    Fail("read", status);
  }
  qr_buffer_free(out);
}

std::string Letters(int n) {
  std::mt19937 rng(42);
  std::string out;
  for (int i = 0; i < n; ++i) {
    out.push_back(static_cast<char>('a' + (rng() % 26U)));
  }
  return out;
}

struct Named {
  const char* name;
  std::string text;
  int32_t ecc;
  int32_t version;
};

struct Shape {
  const char* name;
  int32_t shape;
  int32_t pattern;
};

void BenchCode(const Named& n) {
  const std::string at = std::string("/") + n.name;
  const qr_encode_options encode = EncodeOptions(n.ecc, n.version);
  const Code code = Encode(n.text, encode);
  Time("encode" + at, [&] { Encode(n.text, encode); });
  for (const Shape& s :
       {Shape{"square", 0, 0}, Shape{"circle", 2, 0}, Shape{"liquid", 5, 0},
        Shape{"chain", 8, 0}, Shape{"spiral", 0, 1}, Shape{"rosette", 0, 4},
        Shape{"opart", 0, 6}, Shape{"halftone", 0, 7}}) {
    qr_geometry_options style = Style(s.shape);
    style.pattern_style = s.pattern;
    const std::string id = std::string(s.name) + at;
    Time("geometry/" + id, [&] { qr_buffer_free(Build(code, style)); });
    const Bytes ir = Take(Build(code, style));
    Time("raster8/" + id, [&] { Raster(ir, 8); });
    qr_export_options svg{};
    svg.struct_size = sizeof svg;
    for (qr_rgba& fill : svg.fills) {
      fill.a = 255;
    }
    Time("svg/" + id, [&] {
      qr_buffer* out = nullptr;
      qr_export_svg(ir.data(), static_cast<int64_t>(ir.size()), &svg, &out);
      qr_buffer_free(out);
    });
    Time("analyze/" + id, [&] {
      qr_analysis out{};
      out.struct_size = sizeof out;
      qr_analyze(code.version, n.ecc, code.modules.data(), nullptr, ir.data(),
                 static_cast<int64_t>(ir.size()), &out);
    });
  }
}

void BenchReader() {
  const Code code =
      Encode("https://example.com/menu?table=12", EncodeOptions(1, 1));
  const Bytes ir = Take(Build(code, Style(0)));
  const Image clean = Frame(Raster(ir, 12), false);
  const Image noisy = Frame(Raster(ir, 6), true);
  const Image empty = Frame({}, true);
  Time("read/clean-720p", [&] { Read(clean, ReadOptions(1)); });
  Time("read/noisy-720p", [&] { Read(noisy, ReadOptions(1)); });
  Time("read/no-code-720p", [&] { Read(empty, ReadOptions(0)); });
  Time("read/no-code-second-chance-720p", [&] { Read(empty, ReadOptions(1)); });
  Time("measure/720p", [&] {
    const qr_frame frame = FrameOf(noisy);
    qr_quality out{};
    out.struct_size = sizeof out;
    qr_measure(&frame, &out);
  });
}

}

int main(int argc, char** argv) {
  if (argc > 1) {
    g_budget_ms = std::atoi(argv[1]);
  }
  std::printf("case,runs,p50_us,p95_us\n");
  BenchCode({.name = "v3",
             .text = "https://example.com/menu?table=12",
             .ecc = 1,
             .version = 1});
  BenchCode({.name = "v10", .text = Letters(150), .ecc = 2, .version = 10});
  BenchCode({.name = "v40", .text = Letters(2900), .ecc = 0, .version = 40});
  BenchReader();
  return 0;
}
