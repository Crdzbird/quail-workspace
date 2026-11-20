import 'package:quail/src/analyzer/qr_envelope_violation.dart';
import 'package:quail/src/api/logo_solver.dart';
import 'package:quail/src/api/logo_verdict.dart';
import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/api/qr_logo.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/api/style_struct.dart';
import 'package:quail/src/core/core_arena.dart';
import 'package:quail/src/core/structs_style.dart';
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
  List<QrEnvelopeViolation> check(QrStyle style) => withCore((arena) {
    final options = writeStyle(arena, style);
    final input = arena.struct(envelopeInputStruct)
      ..setI32('logo', _logoFit())
      ..setI32('contrast_milli', ((contrast ?? 0) * 1000).floor())
      ..setI32('module_pixels_milli', ((modulePixels ?? 0) * 1000).floor())
      ..setI32('inverted', inverted ? 1 : 0)
      ..setI32('unmeasured', unmeasuredBrush ? 1 : 0);
    final out = arena.alloc(4);
    checkStatus(
      arena.calls.envelopeCheck(options.address, input.address, out),
      'envelope',
    );
    final bits = arena.memory.getU32(out);
    return [
      for (final v in QrEnvelopeViolation.values)
        if (bits & (1 << v.index) != 0) v,
    ];
  });
}
