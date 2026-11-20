/* SPDX-License-Identifier: Apache-2.0 */
#include <cstddef>
#include <cstdint>
#include <span>

#include "analyzer/analyzer.h"
#include "analyzer/envelope.h"
#include "encoder/tables.h"
#include "geometry_input.h"
#include "quail.h"
#include "quail_buffer.h"

namespace {

using quail::c_api::Guard;

void Fill(const quail::analyzer::Analysis& in, qr_analysis& out) {
  out.score = in.score;
  out.verdict = static_cast<int32_t>(in.verdict);
  out.flags = in.measurements.flags;
  out.wrong_modules = in.measurements.wrong_modules;
  out.hidden_modules = in.measurements.hidden_modules;
  const std::span<qr_check> checks(out.checks);
  for (std::size_t i = 0; i < checks.size(); ++i) {
    const auto& c = in.checks.at(i);
    checks[i] = {
        .value = c.value,
        .ideal = c.threshold.ideal,
        .warn = c.threshold.warn,
        .fail = c.threshold.fail,
        .margin = c.margin,
    };
  }
}

}

extern "C" {

int32_t qr_analyze(int32_t version, int32_t ecc, const uint8_t* modules,
                   const uint8_t* hidden, const uint8_t* ir, int64_t ir_length,
                   qr_analysis* out) {
  return Guard([&]() -> int32_t {
    quail::geometry::Geometry geometry;
    if (out == nullptr || out->struct_size < sizeof(qr_analysis) ||
        modules == nullptr || version < 1 || version > 40 || ecc < 0 ||
        ecc > 3 || !quail::c_api::ParseInput(ir, ir_length, geometry)) {
      return QR_ERR_INVALID_ARGUMENT;
    }
    const int32_t size = quail::encoder::SymbolSize(version);
    const auto cells =
        static_cast<std::size_t>(size) * static_cast<std::size_t>(size);
    const quail::encoder::QrCode code{
        .version = version,
        .ecc = static_cast<quail::encoder::EccLevel>(ecc),
        .mask = 0,
        .size = size,
        .modules = {modules, modules + cells},
    };
    const std::span<const uint8_t> mask =
        hidden == nullptr ? std::span<const uint8_t>()
                          : std::span<const uint8_t>(hidden, cells);
    quail::analyzer::Measurements measured;
    if (!quail::analyzer::Measure(code, mask, geometry, measured)) {
      return QR_ERR_INVALID_ARGUMENT;
    }
    Fill(quail::analyzer::Judge(measured, quail::analyzer::DefaultThresholds()),
         *out);
    return QR_OK;
  });
}

int32_t qr_envelope_check(const qr_geometry_options* options,
                          const qr_envelope_input* input,
                          uint32_t* out_violations) {
  return Guard([&]() -> int32_t {
    quail::geometry::GeometryOptions converted;
    if (options == nullptr || input == nullptr || out_violations == nullptr ||
        input->struct_size < sizeof(qr_envelope_input) || input->logo < 0 ||
        input->logo > 2 || input->contrast_milli < 0 ||
        input->module_pixels_milli < 0 ||
        !quail::c_api::Flag(input->inverted) ||
        !quail::c_api::Flag(input->unmeasured) ||
        !quail::c_api::ToGeometry(*options, converted)) {
      return QR_ERR_INVALID_ARGUMENT;
    }
    const quail::analyzer::EnvelopeInput in{
        .logo = static_cast<quail::analyzer::LogoFit>(input->logo),
        .contrast_milli = input->contrast_milli,
        .module_pixels_milli = input->module_pixels_milli,
        .inverted = input->inverted == 1,
        .unmeasured = input->unmeasured == 1,
    };
    *out_violations = quail::analyzer::CheckEnvelope(converted, in);
    return QR_OK;
  });
}
}
