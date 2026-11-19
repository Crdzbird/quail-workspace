/* SPDX-License-Identifier: Apache-2.0 */
#include <cstdio>
#include <fstream>
#include <ios>
#include <string>

#include "encoder/encoder.h"
#include "export/pdf_writer.h"
#include "export/svg_writer.h"
#include "geometry/builder.h"
#include "geometry/path_ir.h"
#include "raster/rasterizer.h"
#include "style_catalog.h"

namespace {

constexpr int kPixelsPerModule = 8;

void WritePgm(const std::string& path, const quail::raster::Raster& image) {
  std::ofstream out(path, std::ios::binary);
  out << "P5\n" << image.width << " " << image.height << "\n255\n";
  out.write(reinterpret_cast<const char*>(image.gray.data()),
            static_cast<std::streamsize>(image.gray.size()));
}

}

int main(int argc, char** argv) {
  if (argc < 2) {
    std::fprintf(stderr, "usage: export_samples <out dir>\n");
    return 2;
  }
  const std::string dir = argv[1];
  const std::string text = "https://example.com/quail/render-check";
  const std::vector<uint8_t> payload(text.begin(), text.end());
  const auto code =
      quail::encoder::EncodeText(payload, quail::encoder::EncodeOptions{});
  std::ofstream manifest(dir + "/manifest.txt");
  for (const auto& style : quail::test::StyleCatalog()) {
    quail::geometry::Geometry g;
    if (!quail::geometry::BuildGeometry(code.value(), style.options, g)) {
      return 1;
    }
    quail::exporter::SvgOptions svg;
    svg.title = style.name;
    std::ofstream(dir + "/" + style.name + ".svg")
        << quail::exporter::ExportSvg(g, svg);
    quail::exporter::PdfOptions pdf_options;
    pdf_options.module_points = kPixelsPerModule;
    const auto pdf = quail::exporter::ExportPdf(g, pdf_options);
    std::ofstream(dir + "/" + style.name + ".pdf", std::ios::binary)
        .write(reinterpret_cast<const char*>(pdf.data()),
               static_cast<std::streamsize>(pdf.size()));
    const auto ir = quail::geometry::SerializeIr(g);
    std::ofstream(dir + "/" + style.name + ".qpir", std::ios::binary)
        .write(reinterpret_cast<const char*>(ir.data()),
               static_cast<std::streamsize>(ir.size()));
    WritePgm(dir + "/" + style.name + ".pgm",
             quail::raster::Rasterize(g, kPixelsPerModule));
    manifest << style.name << " " << g.width / quail::geometry::kUnit << " "
             << kPixelsPerModule << " " << text << "\n";
  }
  return 0;
}
