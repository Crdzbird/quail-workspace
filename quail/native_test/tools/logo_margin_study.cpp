/* SPDX-License-Identifier: Apache-2.0 */
#include <array>
#include <cstdio>
#include <random>
#include <vector>

#include "encoder/encoder.h"
#include "encoder/tables.h"
#include "logo_render.h"
#include "solver/logo_solver.h"
#include "test_support.h"

namespace {

using quail::encoder::EccLevel;
using quail::solver::LogoRequest;
using quail::solver::LogoShape;

constexpr int32_t kUnit = 1024;

}

int main() {
  const std::array<std::array<int, 2>, 4> budgets = {
      {{1, 4}, {1, 2}, {3, 4}, {1, 1}}};
  const std::array<quail::test::Degradation, 3> levels = {
      {{0, 0}, {1, 25}, {2, 40}}};
  std::printf("budget  | clean     | blur1+n25 | blur2+n40\n");
  for (const auto& budget : budgets) {
    std::printf("%d/%d     ", budget[0], budget[1]);
    for (const auto& degradation : levels) {
      std::mt19937_64 rng(2026);
      int total = 0;
      int read = 0;
      for (int v = 1; v <= 40; v += 3) {
        for (int level = 0; level < 4; ++level) {
          const auto ecc = static_cast<EccLevel>(level);
          const int32_t centre = (quail::encoder::SymbolSize(v) * kUnit) / 2;
          LogoRequest logo{.center_x = centre,
                           .center_y = centre,
                           .width = 2 * kUnit,
                           .height = 2 * kUnit,
                           .shape = LogoShape::kRoundedRect,
                           .corner_radius = kUnit / 2,
                           .padding = kUnit / 2,
                           .budget_numerator = budget[0],
                           .budget_denominator = budget[1]};
          const auto probe = quail::solver::SolveLogo(v, ecc, logo);
          if (probe.max_width == 0) {
            continue;
          }
          logo.width = logo.height = probe.max_width;
          logo.corner_radius = probe.max_width / 4;
          const auto solution = quail::solver::SolveLogo(v, ecc, logo);
          for (int trial = 0; trial < 3; ++trial) {
            const int bytes =
                ((quail::encoder::NumDataCodewords(ecc, v) * 8) - 20) / 10;
            const auto payload = quail::test::RandomPayload(
                rng, quail::test::PayloadKind::kBinary, bytes);
            const quail::encoder::EncodeOptions options{
                ecc,   v,
                v,     quail::encoder::kAutoMask,
                false, quail::encoder::EciPolicy::kNever};
            const auto code = quail::encoder::EncodeBinary(payload, options);
            const auto image = quail::test::RenderWithLogo(
                code.value(), logo, solution.excavated, 5, degradation, rng);
            const auto decoded = quail::test::DecodeRaster(image);
            ++total;
            read += decoded.ok && decoded.bytes == payload ? 1 : 0;
          }
        }
      }
      std::printf("| %3d/%-3d   ", read, total);
    }
    std::printf("\n");
  }
  return 0;
}
