import 'package:quail/src/analyzer/ink_scale.dart';
import 'package:quail/src/analyzer/qr_envelope_violation.dart';
import 'package:quail/src/analyzer/qr_safe_envelope.dart';
import 'package:quail/src/analyzer/qr_style_change.dart';
import 'package:quail/src/analyzer/qr_style_fix.dart';
import 'package:quail/src/analyzer/style_candidates.dart';
import 'package:quail/src/analyzer/style_change_text.dart';
import 'package:quail/src/api/logo_sizing.dart';
import 'package:quail/src/api/logo_solver.dart';
import 'package:quail/src/api/qr_logo.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/reference/qr_code.dart';

/// Moves a style into the safe envelope with the smallest changes it can
/// find (ADR 0033): for each bound the style is past, it tries the nearest
/// allowed setting first and keeps the first one the envelope accepts.
/// With a [code] it then scales thin data modules up until the analyzer
/// judges their ink ok, so the result is ok rather than just inside.
/// Contrast and module size are not part of a style: see `QrPrintCheck` and
/// the contrast helpers of quail_flutter.
final class QrStyleFixer {
  /// Creates a fixer; a logo needs the [code] it sits on.
  const factory({QrCode? code}) = QrStyleFixer._;

  const new _({this.code});

  /// The code the logo sits on.
  final QrCode? code;

  /// [style] (and [logo]) moved inside the envelope where possible.
  QrStyleFix fix(QrStyle style, {QrLogo? logo}) {
    var s = style;
    var l = logo;
    final changes = <QrStyleChange>[];
    List<QrEnvelopeViolation> check(QrStyle t, QrLogo? m) =>
        QrSafeEnvelope(code: code, logo: m).check(t);
    for (final v in check(s, l)) {
      if (v == QrEnvelopeViolation.logo) {
        final smaller = _shrink(l!);
        if (smaller != null) {
          changes.add(QrStyleChange(v, logoChangeText(l, smaller)));
          l = smaller;
        }
        continue;
      }
      for (final candidate in styleCandidates(v, s)) {
        if (!check(candidate, l).contains(v)) {
          changes.add(QrStyleChange(v, styleChangeText(s, candidate)));
          s = candidate;
          break;
        }
      }
    }
    final c = code;
    final inkier = c == null
        ? null
        : inkScaled(c, s, (t) => check(t, l).isEmpty);
    if (inkier != null) {
      final text = styleChangeText(s, inkier);
      changes.add(
        QrStyleChange(QrEnvelopeViolation.dataShape, '$text for ink'),
      );
      s = inkier;
    }
    return QrStyleFix(
      style: s,
      logo: l,
      changes: changes,
      remaining: check(s, l),
    );
  }

  QrLogo? _shrink(QrLogo logo) {
    final c = code ?? (throw ArgumentError('a logo needs the code'));
    final sized = logo.forSymbol(c.size);
    final budgeted = QrLogo(
      width: sized.width,
      height: sized.height,
      shape: sized.shape,
      cornerRadius: sized.cornerRadius,
      padding: sized.padding,
      centerX: sized.centerX,
      centerY: sized.centerY,
      budget: sized.budget > 0.5 ? 0.5 : sized.budget,
      keepAlignment: sized.keepAlignment,
      artwork: sized.artwork,
    );
    final solution = solveLogo(c, budgeted);
    if (solution.fits) {
      return budgeted;
    }
    if (solution.maxWidth <= 0) {
      return null;
    }
    return budgeted.resized(solution.maxWidth, solution.maxHeight);
  }
}
