/* SPDX-License-Identifier: Apache-2.0 */
#include <algorithm>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <iterator>
#include <map>
#include <span>
#include <sstream>
#include <string>
#include <vector>

#include "c_api/quail.h"
#include "quirc.h"

/// Reads the generated corpus that `corpus_dump --all DIR` writes with
/// quail, with zxing-cpp alone (quail without its second chance) and with
/// quirc, and prints a Markdown table of codes read with the right text and
/// times.
namespace {

using Clock = std::chrono::steady_clock;

/// The text of corpus entry `id`, which ends in /p0, /p1 or /p2.
std::string Payload(const std::string& id) {
  switch (id.back()) {
    case '0':
      return "https://example.com/quail/m7?id=42";
    case '1':
      return "Quail reader corpus: medium payload with Unicode "
             "\u00E9\u6F22\u5B57 and punctuation, 1234567890.";
    default:
      return "LONG PAYLOAD FOR VERSION SPREAD 0123456789 abcdef " +
             std::string(380, 'q');
  }
}

struct Image {
  int width = 0;
  int height = 0;
  std::vector<uint8_t> pixels;
};

Image Load(const std::string& path) {
  std::ifstream in(path, std::ios::binary);
  std::string magic;
  int max = 0;
  Image image;
  in >> magic >> image.width >> image.height >> max;
  in.get();
  image.pixels.assign(std::istreambuf_iterator<char>(in), {});
  return image;
}

/// Whether `bytes` holds `text` anywhere; for an empty `text`, whether a
/// result buffer of quail or a payload of quirc holds anything.
bool Holds(std::span<const uint8_t> bytes, const std::string& text) {
  constexpr std::size_t kEmptyResult = 8;
  const std::vector<uint8_t> wanted(text.begin(), text.end());
  return text.empty() ? bytes.size() > kEmptyResult
                      : !std::ranges::search(bytes, wanted).empty();
}

bool ReadQuail(const Image& image, const std::string& text,
               bool second_chance) {
  qr_frame frame{};
  frame.struct_size = sizeof frame;
  frame.pixels = image.pixels.data();
  frame.length = static_cast<int64_t>(image.pixels.size());
  frame.width = image.width;
  frame.height = image.height;
  frame.row_stride = image.width;
  qr_read_options options{};
  options.struct_size = sizeof options;
  options.formats = 1;
  options.try_harder = 1;
  options.try_rotate = 1;
  options.try_invert = 1;
  options.try_downscale = 1;
  options.downscale_threshold = 500;
  options.downscale_factor = 3;
  options.max_symbols = 1;
  options.second_chance = second_chance ? 1 : 0;
  qr_buffer* out = nullptr;
  if (qr_read(&frame, &options, &out) != QR_OK) {
    return false;
  }
  const std::span data(qr_buffer_data(out),
                       static_cast<std::size_t>(qr_buffer_size(out)));
  const bool found = Holds(data, text);
  qr_buffer_free(out);
  return found;
}

bool HasText(const quirc_data& data, const std::string& text) {
  const std::span payload(data.payload,
                          static_cast<std::size_t>(data.payload_len));
  return text.empty() || Holds(payload, text);
}

bool ReadQuirc(const Image& image, const std::string& text) {
  quirc* q = quirc_new();
  quirc_resize(q, image.width, image.height);
  std::ranges::copy(image.pixels, quirc_begin(q, nullptr, nullptr));
  quirc_end(q);
  bool found = false;
  for (int i = 0; i < quirc_count(q) && !found; ++i) {
    quirc_code code;
    quirc_data data;
    quirc_extract(q, i, &code);
    found = quirc_decode(&code, &data) == QUIRC_SUCCESS && HasText(data, text);
    if (!found) {
      quirc_flip(&code);
      found =
          quirc_decode(&code, &data) == QUIRC_SUCCESS && HasText(data, text);
    }
  }
  quirc_destroy(q);
  return found;
}

struct Reader {
  const char* name = "";
  bool (*read)(const Image&, const std::string&) = nullptr;
  std::map<std::string, int> read_by_condition;
  int total = 0;
  int false_reads = 0;
  std::vector<double> hit_micros;
  std::vector<double> empty_micros;
};

double Percentile(std::vector<double> v, double q) {
  if (v.empty()) {
    return 0;
  }
  std::ranges::sort(v);
  return v[static_cast<std::size_t>(q * static_cast<double>(v.size() - 1))];
}

}

int main(int argc, char** argv) {
  if (argc != 2) {
    std::fprintf(stderr, "usage: compare_readers <corpus folder>\n");
    return 2;
  }
  const std::string dir = argv[1];
  std::vector<Reader> readers(3);
  readers[0].name = "quail";
  readers[0].read = [](const Image& image, const std::string& text) {
    return ReadQuail(image, text, true);
  };
  readers[1].name = "zxing-cpp 3.2.2";
  readers[1].read = [](const Image& image, const std::string& text) {
    return ReadQuail(image, text, false);
  };
  readers[2].name = "quirc 92ebeb5";
  readers[2].read = ReadQuirc;
  std::map<std::string, int> codes;
  std::ifstream manifest(dir + "/manifest.tsv");
  for (std::string line; std::getline(manifest, line);) {
    std::istringstream cols(line);
    std::string file;
    std::string id;
    std::string condition;
    std::string positive;
    std::getline(cols, file, '\t');
    std::getline(cols, id, '\t');
    std::getline(cols, condition, '\t');
    std::getline(cols, positive, '\t');
    const Image image = Load(dir + "/" + file);
    const bool has_code = positive == "1";
    const std::string text = has_code ? Payload(id) : "";
    codes[condition] += has_code ? 1 : 0;
    for (Reader& r : readers) {
      const auto start = Clock::now();
      const bool found = r.read(image, text);
      const double micros =
          std::chrono::duration<double, std::micro>(Clock::now() - start)
              .count();
      (has_code ? r.hit_micros : r.empty_micros).push_back(micros);
      r.read_by_condition[condition] += has_code && found ? 1 : 0;
      r.total += has_code && found ? 1 : 0;
      r.false_reads += !has_code && found ? 1 : 0;
    }
  }
  std::printf("| Condition | Codes |");
  for (const Reader& r : readers) {
    std::printf(" %s |", r.name);
  }
  std::printf("\n|---|---|---|---|---|\n");
  int total = 0;
  for (const auto& [condition, count] : codes) {
    if (count == 0) {
      continue;
    }
    total += count;
    std::printf("| %s | %d |", condition.c_str(), count);
    for (Reader& r : readers) {
      std::printf(" %d |", r.read_by_condition[condition]);
    }
    std::printf("\n");
  }
  std::printf("| all | %d |", total);
  for (const Reader& r : readers) {
    std::printf(" %d |", r.total);
  }
  std::printf(
      "\n\n| Reader | Median | p95 | Median without a code | False "
      "reads |\n|---|---|---|---|---|\n");
  for (const Reader& r : readers) {
    std::printf("| %s | %.0f us | %.0f us | %.0f us | %d |\n", r.name,
                Percentile(r.hit_micros, 0.5), Percentile(r.hit_micros, 0.95),
                Percentile(r.empty_micros, 0.5), r.false_reads);
  }
  return 0;
}
