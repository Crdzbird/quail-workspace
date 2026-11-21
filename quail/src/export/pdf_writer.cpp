/* SPDX-License-Identifier: Apache-2.0 */
#include "export/pdf_writer.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <span>

#include "encoder/utf8.h"

namespace quail::exporter {
namespace {

using geometry::Verb;

int64_t Third(int32_t from, int32_t control) {
  return from + ((2 * (static_cast<int64_t>(control) - from)) / 3);
}

void AppendPath(std::string& out, const geometry::Path& path) {
  const auto& pts = path.points();
  std::size_t p = 0;
  const auto pair = [&](std::size_t i) {
    return std::to_string(pts[i]) + " " + std::to_string(pts[i + 1]) + " ";
  };
  int32_t cx = 0;
  int32_t cy = 0;
  for (const uint8_t v : path.verbs()) {
    switch (static_cast<Verb>(v)) {
      case Verb::kMove:
        out += pair(p) + "m\n";
        cx = pts[p];
        cy = pts[p + 1];
        p += 2;
        break;
      case Verb::kLine:
        out += pair(p) + "l\n";
        cx = pts[p];
        cy = pts[p + 1];
        p += 2;
        break;
      case Verb::kQuad:
        out += std::to_string(Third(cx, pts[p])) + " " +
               std::to_string(Third(cy, pts[p + 1])) + " " +
               std::to_string(Third(pts[p + 2], pts[p])) + " " +
               std::to_string(Third(pts[p + 3], pts[p + 1])) + " " +
               pair(p + 2) + "c\n";
        cx = pts[p + 2];
        cy = pts[p + 3];
        p += 4;
        break;
      case Verb::kCubic:
        out += pair(p) + pair(p + 2) + pair(p + 4) + "c\n";
        cx = pts[p + 4];
        cy = pts[p + 5];
        p += 6;
        break;
      case Verb::kClose:
        out += "h\n";
        break;
    }
  }
}

std::string Color(const Rgba& c) {
  const auto part = [](uint8_t v) {
    return FormatDecimal(((v * 10000LL) + 127) / 255, 4);
  };
  return part(c.r) + " " + part(c.g) + " " + part(c.b) + " rg\n";
}

std::string Utf16Hex(const std::string& utf8) {
  std::vector<encoder::CodePoint> points;
  const std::vector<uint8_t> bytes(utf8.begin(), utf8.end());
  if (!encoder::DecodeUtf8(bytes, points)) {
    return "";
  }
  constexpr std::array<char, 16> kDigits = {
      '0', '1', '2', '3', '4', '5', '6', '7',
      '8', '9', 'A', 'B', 'C', 'D', 'E', 'F',
  };
  std::string out = "<FEFF";
  const auto unit = [&](uint32_t u) {
    for (int shift = 12; shift >= 0; shift -= 4) {
      out += kDigits.at((u >> static_cast<unsigned>(shift)) & 0xFU);
    }
  };
  for (const auto& cp : points) {
    if (cp.value < 0x10000) {
      unit(cp.value);
      continue;
    }
    const uint32_t v = cp.value - 0x10000;
    unit(0xD800U + (v >> 10U));
    unit(0xDC00U + (v & 0x3FFU));
  }
  return out + ">";
}

}

std::vector<uint8_t> ExportPdf(const geometry::Geometry& geometry,
                               const PdfOptions& options) {
  if (options.module_points < 1 || options.module_points > 72) {
    return {};
  }
  const int64_t width_pt =
      (static_cast<int64_t>(geometry.width) * options.module_points) /
      geometry::kUnit;
  const int64_t height_pt =
      (static_cast<int64_t>(geometry.height) * options.module_points) /
      geometry::kUnit;
  const std::string a = FormatDecimal(options.module_points * 9765625LL, 10);
  std::string content =
      "q\n" + a + " 0 0 -" + a + " 0 " + std::to_string(height_pt) + " cm\n";
  const geometry::Path background = BackgroundPath(geometry, options.style);
  if (!background.empty()) {
    content += Color(options.style.background);
    AppendPath(content, background);
    content += "f\n";
  }
  const Fills fills = GroupByFill(geometry, options.style);
  for (const FillGroup& group : fills.groups) {
    content += Color(group.fill);
    for (const geometry::Path* path : group.paths) {
      AppendPath(content, *path);
    }
    content += group.nonzero ? "f\n" : "f*\n";
  }
  if (EdgeLayer(geometry) != nullptr) {
    content += "q\n";
    AppendPath(content, geometry.outline);
    content += "W n\n";
    for (const FillGroup& group : fills.edge) {
      content += Color(group.fill);
      for (const geometry::Path* path : group.paths) {
        AppendPath(content, *path);
      }
      content += group.nonzero ? "f\n" : "f*\n";
    }
    content += "Q\n";
  }
  content += "Q\n";
  const std::string title = Utf16Hex(options.title);
  const std::array<std::string, 5> objects = {
      "<< /Type /Catalog /Pages 2 0 R >>",
      "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
      "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 " +
          std::to_string(width_pt) + " " + std::to_string(height_pt) +
          "] /Contents 4 0 R /Resources << >> >>",
      "<< /Length " + std::to_string(content.size()) + " >>\nstream\n" +
          content + "endstream",
      "<< /Producer (quail)" + (title.empty() ? "" : " /Title " + title) +
          " >>",
  };
  std::string pdf = "%PDF-1.4\n%\xE2\xE3\xCF\xD3\n";
  std::array<std::size_t, 5> offsets{};
  for (std::size_t i = 0; i < objects.size(); ++i) {
    offsets.at(i) = pdf.size();
    pdf += std::to_string(i + 1) + " 0 obj\n" + objects.at(i) + "\nendobj\n";
  }
  const std::size_t xref = pdf.size();
  pdf += "xref\n0 6\n0000000000 65535 f \n";
  for (const std::size_t offset : offsets) {
    std::string const digits = std::to_string(offset);
    pdf += std::string(10 - digits.size(), '0') + digits + " 00000 n \n";
  }
  pdf += "trailer\n<< /Size 6 /Root 1 0 R /Info 5 0 R >>\nstartxref\n" +
         std::to_string(xref) + "\n%%EOF\n";
  return {pdf.begin(), pdf.end()};
}

}
