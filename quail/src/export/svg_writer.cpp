/* SPDX-License-Identifier: Apache-2.0 */
#include "export/svg_writer.h"

#include <array>
#include <charconv>
#include <cstddef>
#include <cstdint>
#include <initializer_list>
#include <string>

#include "geometry/fixed_trig.h"

namespace quail::exporter {
namespace {

using geometry::Verb;

std::string Escape(const std::string& text) {
  std::string out;
  for (const char c : text) {
    switch (c) {
      case '&':
        out += "&amp;";
        break;
      case '<':
        out += "&lt;";
        break;
      case '>':
        out += "&gt;";
        break;
      case '"':
        out += "&quot;";
        break;
      case '\'':
        out += "&apos;";
        break;
      default:
        out += c;
    }
  }
  return out;
}

std::string Hex(const Rgba& c) {
  constexpr std::array<char, 16> kDigits = {
      '0', '1', '2', '3', '4', '5', '6', '7',
      '8', '9', 'a', 'b', 'c', 'd', 'e', 'f',
  };
  std::string out = "#";
  for (const uint8_t v : {c.r, c.g, c.b}) {
    out += kDigits.at(v >> 4U);
    out += kDigits.at(v & 0xFU);
  }
  return out;
}

/// A letter and six numbers of at most 11 characters, each after a space.
constexpr std::size_t kLongestCommand = 80;

class PathData {
 public:
  void Append(const geometry::Path& path) {
    const auto& pts = path.points();
    out_.reserve(out_.size() + (4 * pts.size()) + path.verbs().size());
    std::size_t p = 0;
    for (const uint8_t v : path.verbs()) {
      switch (static_cast<Verb>(v)) {
        case Verb::kMove:
          Command('m', {D(pts[p], x_), D(pts[p + 1], y_)});
          Move(pts[p], pts[p + 1]);
          sx_ = x_;
          sy_ = y_;
          p += 2;
          break;
        case Verb::kLine:
          Line(pts[p], pts[p + 1]);
          p += 2;
          break;
        case Verb::kQuad:
          Command('q', {
                           D(pts[p], x_),
                           D(pts[p + 1], y_),
                           D(pts[p + 2], x_),
                           D(pts[p + 3], y_),
                       });
          Move(pts[p + 2], pts[p + 3]);
          p += 4;
          break;
        case Verb::kCubic:
          Command('c', {
                           D(pts[p], x_),
                           D(pts[p + 1], y_),
                           D(pts[p + 2], x_),
                           D(pts[p + 3], y_),
                           D(pts[p + 4], x_),
                           D(pts[p + 5], y_),
                       });
          Move(pts[p + 4], pts[p + 5]);
          p += 6;
          break;
        case Verb::kClose:
          out_ += 'z';
          Move(sx_, sy_);
          break;
      }
    }
  }

  [[nodiscard]] const std::string& str() const { return out_; }

 private:
  void Line(int32_t x, int32_t y) {
    if (y == y_) {
      Command('h', {D(x, x_)});
    }
    if (x == x_ && y != y_) {
      Command('v', {D(y, y_)});
    }
    if (x != x_ && y != y_) {
      Command('l', {D(x, x_), D(y, y_)});
    }
    Move(x, y);
  }

  void Command(char c, std::initializer_list<int64_t> values) {
    std::array<char, kLongestCommand> text{};
    char* at = text.data();
    char* const end = at + text.size();
    *at++ = c;
    bool first = true;
    for (const int64_t v : values) {
      if (!first && v >= 0) {
        *at++ = ' ';
      }
      at = std::to_chars(at, end, v).ptr;
      first = false;
    }
    out_.append(text.data(), at);
  }

  static int64_t D(int32_t to, int32_t from) {
    return static_cast<int64_t>(to) - from;
  }

  void Move(int32_t x, int32_t y) {
    x_ = x;
    y_ = y;
  }

  std::string out_;
  int32_t x_ = 0;
  int32_t y_ = 0;
  int32_t sx_ = 0;
  int32_t sy_ = 0;
};

/// A short id for the clip path with data `d`: FNV-1a 32 in hex, so
/// several codes can share one HTML page.
std::string ClipId(const std::string& d) {
  uint32_t h = 2166136261U;
  for (const char c : d) {
    h ^= static_cast<uint8_t>(c);
    h *= 16777619U;
  }
  constexpr std::string_view kHex = "0123456789abcdef";
  std::string out(8, '0');
  for (std::size_t i = 0; i < 8; ++i) {
    out[7 - i] = kHex.at((h >> (4U * i)) & 0xFU);
  }
  return out;
}

std::string PathElement(const Rgba& fill, const std::string& data,
                        bool nonzero = false,
                        const std::string& gradient = "") {
  std::string out = "<path fill=\"" +
                    (gradient.empty() ? Hex(fill) : "url(#" + gradient + ")") +
                    "\"";
  if (gradient.empty() && fill.a < 255) {
    out +=
        " fill-opacity=\"" + FormatDecimal((fill.a * 10000LL) / 255, 4) + "\"";
  }
  return out +
         (nonzero ? R"( fill-rule="nonzero" d=")"
                  : R"( fill-rule="evenodd" d=")") +
         data + "\"/>";
}

bool UsesGradient(const Fills& fills) {
  for (const auto* list : {&fills.groups, &fills.edge}) {
    for (const FillGroup& group : *list) {
      if (group.gradient) {
        return true;
      }
    }
  }
  return false;
}

/// The stops and end points of `gradient` across the canvas of `geometry`:
/// from the centre minus half the width times the cosine and half the
/// height times the sine of its angle to the centre plus those (ADR 0028).
std::string GradientBody(const geometry::Geometry& geometry,
                         const Gradient& gradient) {
  const int64_t cx = geometry.width / 2;
  const int64_t cy = geometry.height / 2;
  const int64_t dx = geometry::RoundQ30(cx * geometry::CosQ30(gradient.angle));
  const int64_t dy = geometry::RoundQ30(cy * geometry::SinQ30(gradient.angle));
  std::string out =
      R"( gradientUnits="userSpaceOnUse" x1=")" + std::to_string(cx - dx) +
      "\" y1=\"" + std::to_string(cy - dy) + "\" x2=\"" +
      std::to_string(cx + dx) + "\" y2=\"" + std::to_string(cy + dy) + "\">";
  const auto last = static_cast<int64_t>(gradient.colors.size()) - 1;
  for (int64_t i = 0; i <= last; ++i) {
    const auto at = static_cast<std::size_t>(i);
    const int64_t offset = gradient.stops.size() == gradient.colors.size()
                               ? gradient.stops.at(at)
                               : (i * geometry::kTurn) / last;
    const Rgba& c = gradient.colors.at(at);
    out +=
        "<stop offset=\"" +
        FormatDecimal(
            ((offset * 10000) + (geometry::kTurn / 2)) / geometry::kTurn, 4) +
        "\" stop-color=\"" + Hex(c) + "\"";
    if (c.a < 255) {
      out +=
          " stop-opacity=\"" + FormatDecimal((c.a * 10000LL) / 255, 4) + "\"";
    }
    out += "/>";
  }
  return out;
}

}

std::string ExportSvg(const geometry::Geometry& geometry,
                      const SvgOptions& options) {
  const std::string w = std::to_string(geometry.width);
  const std::string h = std::to_string(geometry.height);
  std::string out =
      R"(<svg xmlns="http://www.w3.org/2000/svg" version="1.1" viewBox="0 0 )" +
      w + " " + h + "\"";
  if (options.width_px > 0) {
    const int64_t height =
        (static_cast<int64_t>(options.width_px) * geometry.height) /
        geometry.width;
    out += " width=\"" + std::to_string(options.width_px) + "\" height=\"" +
           std::to_string(height) + "\"";
  }
  out += " role=\"img\"";
  if (!options.title.empty()) {
    out += " aria-label=\"" + Escape(options.title) + "\"";
  }
  out += '>';
  if (!options.title.empty()) {
    out += "<title>" + Escape(options.title) + "</title>";
  }
  if (!options.description.empty()) {
    out += "<desc>" + Escape(options.description) + "</desc>";
  }
  const geometry::Path background = BackgroundPath(geometry, options.style);
  if (!background.empty()) {
    PathData data;
    data.Append(background);
    out += PathElement(options.style.background, data.str());
  }
  const Fills fills = GroupByFill(geometry, options.style);
  std::string gradient;
  if (UsesGradient(fills)) {
    const std::string body = GradientBody(geometry, options.style.gradient);
    gradient = "quail-gradient-" + ClipId(body);
    out += "<defs><linearGradient id=\"" + gradient + "\"" + body +
           "</linearGradient></defs>";
  }
  for (const FillGroup& group : fills.groups) {
    PathData data;
    for (const geometry::Path* path : group.paths) {
      data.Append(*path);
    }
    out += PathElement(group.fill, data.str(), group.nonzero,
                       group.gradient ? gradient : "");
  }
  if (EdgeLayer(geometry) != nullptr) {
    PathData clip;
    clip.Append(geometry.outline);
    const std::string id = "quail-outline-" + ClipId(clip.str());
    out += "<clipPath id=\"" + id + "\"><path d=\"" + clip.str() +
           "\"/></clipPath><g clip-path=\"url(#" + id + ")\">";
    for (const FillGroup& group : fills.edge) {
      PathData cells;
      for (const geometry::Path* path : group.paths) {
        cells.Append(*path);
      }
      out += PathElement(group.fill, cells.str(), group.nonzero,
                         group.gradient ? gradient : "");
    }
    out += "</g>";
  }
  return out + "</svg>\n";
}

}
