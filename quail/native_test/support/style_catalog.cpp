/* SPDX-License-Identifier: Apache-2.0 */
#include "style_catalog.h"

#include <array>
#include <cstdint>
#include <utility>

namespace quail::test {
namespace {

using geometry::EyeShape;
using geometry::EyeStyle;
using geometry::GeometryOptions;
using geometry::kUnit;
using geometry::ModuleShape;
using geometry::ModuleStyle;

struct ModuleCase {
  const char* name;
  ModuleStyle style;
};

struct EyeCase {
  const char* name;
  EyeStyle frame;
  EyeStyle ball;
};

}

std::vector<NamedStyle> StyleCatalog() {
  const std::array<ModuleCase, 8> modules = {{
      {"square", {ModuleShape::kSquare, kUnit, 0}},
      {"square90", {ModuleShape::kSquare, (kUnit * 9) / 10, 0}},
      {"rounded", {ModuleShape::kRounded, kUnit, kUnit / 3}},
      {"circle", {ModuleShape::kCircle, kUnit, 0}},
      {"dots80", {ModuleShape::kCircle, (kUnit * 8) / 10, 0}},
      {"diamond", {ModuleShape::kDiamond, kUnit, 0}},
      {"connected", {ModuleShape::kConnected, kUnit, kUnit / 2}},
      {"liquid", {ModuleShape::kLiquid, kUnit, kUnit / 2}},
  }};
  const int32_t r = 2 * kUnit;
  const std::array<EyeCase, 6> eyes = {{
      {"eyes-square", {}, {}},
      {"eyes-rounded",
       {EyeShape::kRounded, {r, r, r, r}, true},
       {EyeShape::kRounded, {kUnit, kUnit, kUnit, kUnit}, true}},
      {"eyes-leaf",
       {EyeShape::kRounded, {r, 0, r, 0}, true},
       {EyeShape::kRounded, {kUnit, 0, kUnit, 0}, true}},
      {"eyes-circle",
       {EyeShape::kCircle, {}, true},
       {EyeShape::kCircle, {}, true}},
      {"eyes-diamond-ball", {}, {EyeShape::kDiamond, {}, true}},
      {"eyes-as-data",
       {EyeShape::kAsData, {}, true},
       {EyeShape::kAsData, {}, true}},
  }};
  std::vector<NamedStyle> out;
  for (const ModuleCase& m : modules) {
    for (const EyeCase& e : eyes) {
      GeometryOptions o;
      o.data = m.style;
      o.timing = m.style;
      o.finder_frame = e.frame;
      o.finder_ball = e.ball;
      o.alignment_frame = e.frame.shape == EyeShape::kCircle
                              ? EyeStyle{EyeShape::kCircle, {}, false}
                              : EyeStyle{};
      o.alignment_ball = e.ball.shape == EyeShape::kCircle
                             ? EyeStyle{EyeShape::kCircle, {}, false}
                             : EyeStyle{};
      out.push_back({std::string(m.name) + "+" + e.name, o});
    }
  }
  GeometryOptions circle;
  circle.data = modules[6].style;
  circle.silhouette.kind = geometry::SilhouetteKind::kCircle;
  circle.finder_frame = eyes[1].frame;
  circle.finder_ball = eyes[1].ball;
  out.push_back({"silhouette-circle+connected", circle});
  GeometryOptions separate;
  separate.timing_as_data = false;
  separate.timing = modules[5].style;
  separate.data = modules[3].style;
  out.push_back({"timing-separate", separate});
  GeometryOptions tight;
  tight.quiet_zone = 1;
  out.push_back({"quiet-zone-1", tight});
  return out;
}

}
