/* SPDX-License-Identifier: Apache-2.0 */
#include "reader/second_chance.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <numbers>
#include <span>
#include <string>
#include <utility>
#include <vector>

#include "ImageView.h"
#include "reader/components.h"
#include "reader/finder_detector.h"
#include "reader/gray_image.h"
#include "reader/homography.h"
#include "reader/matrix_decoder.h"
#include "reader/payload_parser.h"
#include "reader/symbol.h"

namespace quail::reader {
namespace {

struct Triple {
  NestedPattern a;
  NestedPattern b;
  NestedPattern c;
  double score = 0;
};

struct Context {
  const GrayImage* gray = nullptr;
  const std::vector<uint8_t>* bin = nullptr;
  const std::vector<NestedPattern>* aligns = nullptr;
  std::span<const uint8_t> hidden;
  int factor = 1;
  bool inverted = false;
};

double Dist(const NestedPattern& p, const NestedPattern& q) {
  return std::hypot(p.x - q.x, p.y - q.y);
}

std::vector<Triple> Triples(const std::vector<NestedPattern>& f) {
  std::vector<Triple> out;
  const std::size_t n = std::min<std::size_t>(f.size(), 24);
  for (std::size_t i = 0; i < n; ++i) {
    for (std::size_t j = 0; j < n; ++j) {
      for (std::size_t k = j + 1; k < n; ++k) {
        if (i == j || i == k) {
          continue;
        }
        const auto& a = f[i];
        const auto& b = f[j];
        const auto& c = f[k];
        const double ab = Dist(a, b);
        const double ac = Dist(a, c);
        const double sides = std::max({a.side, b.side, c.side}) /
                             std::min({a.side, b.side, c.side});
        const double cosine =
            (((b.x - a.x) * (c.x - a.x)) + ((b.y - a.y) * (c.y - a.y))) /
            (ab * ac);
        const double ratio = ab / ac;
        if (ab < 1.4 * a.side || ratio < 0.7 || ratio > 1.43 ||
            std::abs(cosine) > 0.3 || sides > 1.7) {
          continue;
        }
        out.push_back({
            .a = a,
            .b = b,
            .c = c,
            .score = std::abs(cosine) + std::abs(1 - ratio) + (sides - 1),
        });
      }
    }
  }
  std::ranges::sort(
      out, [](const Triple& x, const Triple& y) { return x.score < y.score; });
  return out;
}

bool Sample(const Context& ctx, const Homography& h, int size,
            std::vector<uint8_t>& modules) {
  modules.assign(
      static_cast<std::size_t>(size) * static_cast<std::size_t>(size), 0);
  for (int y = 0; y < size; ++y) {
    for (int x = 0; x < size; ++x) {
      double px = 0;
      double py = 0;
      if (!MapPoint(h, x + 0.5, y + 0.5, px, py) || px < 0 || py < 0 ||
          px >= ctx.gray->width || py >= ctx.gray->height) {
        return false;
      }
      const auto at = (static_cast<std::size_t>(py) *
                       static_cast<std::size_t>(ctx.gray->width)) +
                      static_cast<std::size_t>(px);
      modules[(static_cast<std::size_t>(y) * static_cast<std::size_t>(size)) +
              static_cast<std::size_t>(x)] = (*ctx.bin)[at];
    }
  }
  return true;
}

bool Build(const NestedPattern& a, const NestedPattern& b,
           const NestedPattern& c, const NestedPattern* d, int size,
           Homography& h) {
  const double n = size;
  if (d == nullptr) {
    const double ex = b.x + c.x - a.x;
    const double ey = b.y + c.y - a.y;
    return SolveHomography(
        {3.5, 3.5, n - 3.5, 3.5, 3.5, n - 3.5, n - 3.5, n - 3.5},
        {a.x, a.y, b.x, b.y, c.x, c.y, ex, ey}, h);
  }
  return SolveHomography(
      {3.5, 3.5, n - 3.5, 3.5, 3.5, n - 3.5, n - 6.5, n - 6.5},
      {a.x, a.y, b.x, b.y, c.x, c.y, d->x, d->y}, h);
}

const NestedPattern* Alignment(const Context& ctx, const Homography& affine,
                               int size, double module) {
  double ex = 0;
  double ey = 0;
  if (size < 25 || !MapPoint(affine, size - 6.5, size - 6.5, ex, ey)) {
    return nullptr;
  }
  const NestedPattern* best = nullptr;
  double best_d = 4 * module;
  for (const auto& p : *ctx.aligns) {
    const double d = std::hypot(p.x - ex, p.y - ey);
    if (d < best_d && p.side > 3 * module && p.side < 7 * module) {
      best_d = d;
      best = &p;
    }
  }
  return best;
}

int32_t ContentType(const Payload& p, bool text) {
  if (p.gs1) {
    return 3;
  }
  if (p.eci >= 0 && !text) {
    return 5;
  }
  return text ? 0 : 1;
}

bool ToSymbol(const MatrixResult& m, const Homography& h, double angle,
              bool mirrored, const Context& ctx, Symbol& out) {
  Payload p;
  if (!ParsePayload(m.data, m.version, p)) {
    return false;
  }
  const bool text = PayloadText(p, out.text);
  out.version = m.version;
  out.ecc = static_cast<int32_t>(m.ecc);
  out.mask = m.mask;
  out.uec = 1000 - ((1000 * 2 * m.worst_used) / std::max(1, m.worst_ecc));
  out.uec = std::clamp(out.uec, 0, 1000);
  out.orientation = static_cast<int32_t>(std::lround(angle));
  out.flags = (mirrored ? 1U : 0U) | (ctx.inverted ? 2U : 0U) |
              (p.eci >= 0 ? 4U : 0U) | kFlagSecondChance;
  out.content_type = ContentType(p, text);
  out.sequence_size = p.sequence_size;
  out.sequence_index = p.sequence_index;
  out.sequence_id =
      p.sequence_parity < 0 ? "" : std::to_string(p.sequence_parity);
  out.format = "QR Code";
  out.symbology = p.eci >= 0 ? "]Q2" : "]Q1";
  out.bytes = p.bytes;
  const auto side = static_cast<double>((m.version * 4) + 17);
  const std::array<double, 4> grid_x = {0, side, side, 0};
  const std::array<double, 4> grid_y = {0, 0, side, side};
  for (std::size_t i = 0; i < 4; ++i) {
    double x = 0;
    double y = 0;
    MapPoint(h, grid_x.at(i), grid_y.at(i), x, y);
    out.corners.at(i) = {
        .x = static_cast<int32_t>(std::lround(x * ctx.factor)),
        .y = static_cast<int32_t>(std::lround(y * ctx.factor)),
    };
  }
  return true;
}

std::vector<int> Versions(double ab, double ac, double module) {
  const double span = (ab + ac) / 2;
  std::vector<int> versions;
  for (int v = 1; v <= 40; ++v) {
    const double m = span / ((4 * v) + 10);
    if (m > module / 1.45 && m < module * 1.45) {
      versions.push_back(v);
    }
  }
  std::ranges::sort(versions, [&](int x, int y) {
    return std::abs((span / ((4 * x) + 10)) - module) <
           std::abs((span / ((4 * y) + 10)) - module);
  });
  versions.resize(std::min<std::size_t>(versions.size(), 3));
  return versions;
}

bool TryCorners(const Context& ctx, const NestedPattern& a,
                const NestedPattern& b, const NestedPattern& c, int size,
                double module, std::vector<uint8_t>& modules, Homography& h,
                MatrixResult& m) {
  Homography affine;
  if (!Build(a, b, c, nullptr, size, affine)) {
    return false;
  }
  const NestedPattern* d = Alignment(ctx, affine, size, module);
  const auto cells =
      static_cast<std::size_t>(size) * static_cast<std::size_t>(size);
  const auto hint =
      ctx.hidden.size() == cells ? ctx.hidden : std::span<const uint8_t>();
  for (const bool use_d : {true, false}) {
    h = affine;
    if (use_d && (d == nullptr || !Build(a, b, c, d, size, h))) {
      continue;
    }
    m = MatrixResult{};
    if (Sample(ctx, h, size, modules) && DecodeMatrix(modules, size, hint, m)) {
      return true;
    }
  }
  return false;
}

bool TryTriple(const Context& ctx, const Triple& t, Symbol& out) {
  const double ab = Dist(t.a, t.b);
  const double ac = Dist(t.a, t.c);
  const double theta = std::atan2(t.b.y - t.a.y, t.b.x - t.a.x);
  const double box =
      (1 + std::abs(std::cos(theta)) + std::abs(std::sin(theta))) / 2;
  const double module = (t.a.side + t.b.side + t.c.side) / (3 * 7 * box);
  std::vector<uint8_t> modules;
  for (const int v : Versions(ab, ac, module)) {
    const int size = (4 * v) + 17;
    for (const bool swap : {false, true}) {
      const auto& b = swap ? t.c : t.b;
      const auto& c = swap ? t.b : t.c;
      Homography h;
      MatrixResult m;
      if (!TryCorners(ctx, t.a, b, c, size, ab / (size - 7), modules, h, m)) {
        continue;
      }
      const double cross =
          ((b.x - t.a.x) * (c.y - t.a.y)) - ((b.y - t.a.y) * (c.x - t.a.x));
      return ToSymbol(m, h, theta * 180 / std::numbers::pi, cross < 0, ctx,
                      out);
    }
  }
  return false;
}

/// Reads the symbols whose finder patterns show in `bin`, sampling modules
/// from `sampled` (the same image before its dark pixels were grown).
void ReadSymbols(const GrayImage& gray, const std::vector<uint8_t>& bin,
                 Context ctx, int max_symbols, std::vector<Symbol>& out) {
  constexpr std::size_t kMaxParts = 20000;
  constexpr int kMaxAttempts = 12;
  const auto parts = LabelDark(bin, gray.width, gray.height, kMaxParts);
  const auto triples = Triples(FindNested(parts, 0.25, 0.62));
  if (triples.empty()) {
    return;
  }
  const auto aligns = FindNested(parts, 0.1, 0.34);
  ctx.aligns = &aligns;
  int attempts = 0;
  for (const Triple& t : triples) {
    Symbol s;
    if (++attempts > kMaxAttempts ||
        std::cmp_greater_equal(out.size(), max_symbols)) {
      return;
    }
    if (TryTriple(ctx, t, s) && std::ranges::none_of(out, [&](const Symbol& o) {
          return o.bytes == s.bytes;
        })) {
      out.push_back(s);
    }
  }
}

}

std::vector<Symbol> SecondChance(const ZXing::ImageView& view,
                                 std::span<const uint8_t> hidden,
                                 int max_symbols) {
  std::vector<Symbol> out;
  const int factor = std::max(1, std::max(view.width(), view.height()) / 1000);
  const GrayImage gray = ToGray(view, factor);
  if (gray.width < 21 || gray.height < 21) {
    return out;
  }
  const int radius = std::max(6, std::min(gray.width, gray.height) / 20);
  const auto images = Binarize(gray, radius);
  for (const bool inverted : {false, true}) {
    const std::vector<uint8_t>& sampled = images.at(inverted ? 1 : 0);
    const Context ctx{
        .gray = &gray,
        .bin = &sampled,
        .aligns = nullptr,
        .hidden = hidden,
        .factor = factor,
        .inverted = inverted,
    };
    ReadSymbols(gray, sampled, ctx, max_symbols, out);
    if (out.empty()) {
      ReadSymbols(gray, Grow(sampled, gray.width), ctx, max_symbols, out);
    }
    if (!out.empty()) {
      return out;
    }
  }
  return out;
}

}
