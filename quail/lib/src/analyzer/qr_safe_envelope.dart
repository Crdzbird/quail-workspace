import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:quail/src/analyzer/qr_envelope_violation.dart';
import 'package:quail/src/api/logo_solver.dart';
import 'package:quail/src/api/logo_verdict.dart';
import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/api/qr_logo.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/api/style_struct.dart';
import 'package:quail/src/native/analyzer_native.dart';
import 'package:quail/src/native/envelope_input_struct.dart';
import 'package:quail/src/native/geometry_options_struct.dart';
import 'package:quail/src/reference/qr_code.dart';

/// The safe envelope (R6, ADR 0022): styles inside it are shown by the
/// regression suite to decode with zxing-cpp and the quail reader. Bounds
/// that need [contrast] or [modulePixels] are checked only when given; a
/// [logo] needs the [code] it sits on.
final class QrSafeEnvelope {
  /// Creates the inputs of an envelope check.
  const factory({
    QrCode? code,
    QrLogo? logo,
    double? contrast,
    double? modulePixels,
    bool inverted,
    bool unmeasuredBrush,
  }) = QrSafeEnvelope._;

  const new _({
    this.code,
    this.logo,
    this.contrast,
    this.modulePixels,
    this.inverted = false,
    this.unmeasuredBrush = false,
  });

  /// The code the [logo] sits on.
  final QrCode? code;

  /// The logo, if any.
  final QrLogo? logo;

  /// Worst WCAG contrast ratio between dark and light modules.
  final double? contrast;

  /// Drawn device pixels per module.
  final double? modulePixels;

  /// Light modules on a dark background.
  final bool inverted;

  /// A brush whose contrast cannot be measured, such as a shader.
  final bool unmeasuredBrush;

  int _logoFit() {
    final l = logo;
    if (l == null) {
      return 0;
    }
    final c = code ?? (throw ArgumentError('a logo needs the code'));
    final fits = solveLogo(c, l).verdict == LogoVerdict.fits;
    return fits && l.budget <= 0.5 ? 1 : 2;
  }

  /// The violations of [style]; empty when it lies inside the envelope.
  List<QrEnvelopeViolation> check(QrStyle style) => using((arena) {
    ensureAbi();
    final options = arena<GeometryOptionsStruct>();
    writeStyle(options, style, arena);
    final input = arena<EnvelopeInputStruct>();
    input.ref
      ..structSize = sizeOf<EnvelopeInputStruct>()
      ..logo = _logoFit()
      ..contrastMilli = ((contrast ?? 0) * 1000).floor()
      ..modulePixelsMilli = ((modulePixels ?? 0) * 1000).floor()
      ..inverted = inverted ? 1 : 0
      ..unmeasured = unmeasuredBrush ? 1 : 0;
    final out = arena<Uint32>();
    checkStatus(qrEnvelopeCheck(options, input, out), 'envelope');
    return [
      for (final v in QrEnvelopeViolation.values)
        if (out.value & (1 << v.index) != 0) v,
    ];
  });
}
