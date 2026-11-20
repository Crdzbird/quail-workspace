/* SPDX-License-Identifier: Apache-2.0 */
#include <cstdint>
#include <string>
#include <vector>

#include "geometry/silhouette.h"
#include "geometry/style.h"
#include "outlines.h"
#include "style_catalog.h"

namespace quail::test {
namespace {

using geometry::SilhouetteFit;
using geometry::SilhouetteKind;
using geometry::SilhouetteSpec;

NamedStyle Outline(const std::string& name, SilhouetteSpec spec,
                   int32_t padding = 0) {
  geometry::GeometryOptions o;
  o.silhouette = std::move(spec);
  o.outer_padding = padding;
  return {"outline-" + name, o};
}

SilhouetteSpec Kind(SilhouetteKind kind, int32_t param = 0,
                    SilhouetteFit fit = SilhouetteFit::kSymbol) {
  return {.kind = kind, .param = param, .points = {}, .fit = fit};
}

SilhouetteSpec Polygon(std::vector<int32_t> points) {
  return {.kind = SilhouetteKind::kPolygon,
          .param = 0,
          .points = std::move(points),
          .fit = SilhouetteFit::kSymbol};
}

}

std::vector<NamedStyle> SilhouetteCatalog() {
  std::vector<NamedStyle> out = {
      Outline("circle", Kind(SilhouetteKind::kCircle)),
      Outline("circle-quiet-zone",
              Kind(SilhouetteKind::kCircle, 0, SilhouetteFit::kQuietZone)),
      Outline("rounded-square", Kind(SilhouetteKind::kRoundedSquare, 400)),
      Outline("squircle-4", Kind(SilhouetteKind::kSquircle, 4)),
      Outline("squircle-8", Kind(SilhouetteKind::kSquircle, 8)),
      Outline("square-padding-2", Kind(SilhouetteKind::kSquare), 2),
      Outline("circle-padding-2", Kind(SilhouetteKind::kCircle), 2),
  };
  for (const char* name :
       {"hexagon", "heart", "star", "shield", "speech-bubble"}) {
    out.push_back(Outline(name, Polygon(OutlinePoints(name))));
  }
  for (uint32_t seed = 1; seed <= 3; ++seed) {
    out.push_back(Outline("random-" + std::to_string(seed),
                          Polygon(RandomOutline(seed, 16))));
  }
  return out;
}

}
