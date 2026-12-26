/* SPDX-License-Identifier: Apache-2.0 */
#include <cstdint>
#include <utility>

#include "quail.h"
#include "quail_buffer.h"
#include "solver/logo_solver.h"

extern "C" int32_t qr_logo_solve(int32_t version, int32_t ecc,
                                 const qr_logo_options* options,
                                 qr_logo_result* result,
                                 qr_buffer** out_hidden) {
  return quail::c_api::Guard([&]() -> int32_t {
    if (options == nullptr || result == nullptr || out_hidden == nullptr ||
        options->struct_size < sizeof(qr_logo_options) ||
        result->struct_size < sizeof(qr_logo_result) || ecc < 0 || ecc > 3 ||
        options->shape < 0 || options->shape > 2 ||
        (options->keep_alignment != 0 && options->keep_alignment != 1)) {
      return QR_ERR_INVALID_ARGUMENT;
    }
    *out_hidden = nullptr;
    const quail::solver::LogoRequest request{
        .center_x = options->center_x,
        .center_y = options->center_y,
        .width = options->width,
        .height = options->height,
        .shape = static_cast<quail::solver::LogoShape>(options->shape),
        .corner_radius = options->corner_radius,
        .padding = options->padding,
        .budget_numerator = options->budget_numerator,
        .budget_denominator = options->budget_denominator,
        .keep_alignment = options->keep_alignment == 1,
        .artwork = options->artwork,
        .artwork_width = options->artwork_width,
        .artwork_height = options->artwork_height,
    };
    quail::solver::LogoSolution solution = quail::solver::SolveLogo(
        version, static_cast<quail::encoder::EccLevel>(ecc), request);
    if (solution.verdict == quail::solver::LogoVerdict::kInvalid) {
      return QR_ERR_INVALID_ARGUMENT;
    }
    result->verdict = static_cast<int32_t>(solution.verdict);
    result->worst_affected = solution.worst_affected;
    result->allowed = solution.allowed;
    result->max_width = solution.max_width;
    result->max_height = solution.max_height;
    result->kept_alignment = solution.kept_alignment;
    if (solution.verdict != quail::solver::LogoVerdict::kFits) {
      return QR_OK;
    }
    return quail::c_api::Emit(std::move(solution.excavated), out_hidden);
  });
}
