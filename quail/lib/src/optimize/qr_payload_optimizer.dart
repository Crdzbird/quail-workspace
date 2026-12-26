import 'package:quail/src/api/qr_encoder.dart';
import 'package:quail/src/optimize/payload_rewrites.dart';
import 'package:quail/src/optimize/qr_payload_suggestion.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/encode_exception.dart';
import 'package:quail/src/reference/encode_options.dart';
import 'package:quail/src/reference/qr_code.dart';

EncodeOptions _with(EncodeOptions o, EccLevel ecc, int version) =>
    EncodeOptions(
      ecc: ecc,
      minVersion: version,
      maxVersion: version,
      mask: o.mask,
      boostEcc: false,
      eci: o.eci,
    );

/// Finds a shorter way to write a payload with the same meaning, so the
/// code needs fewer modules or holds more error correction (ADR 0039): URL
/// scheme and host in capitals, no default port or lone root slash, phone
/// numbers as digits, vCards as MeCards when nothing is lost.
final class QrPayloadOptimizer {
  /// Creates an optimizer encoding with [options]. [caseInsensitivePath]
  /// says URL paths and queries ignore case, so whole URLs may be written
  /// in capitals.
  const factory({EncodeOptions options, bool caseInsensitivePath}) =
      QrPayloadOptimizer._;

  const new _({
    this.options = const EncodeOptions(),
    this.caseInsensitivePath = false,
  });

  /// How payloads are encoded.
  final EncodeOptions options;

  /// Whether URL paths ignore case.
  final bool caseInsensitivePath;

  /// The best rewrite of [text]; [text] itself when none helps.
  QrPayloadSuggestion optimize(String text) {
    final encoder = QrEncoder(options: options);
    final before = encoder.encode(text);
    var best = (text: text, code: before);
    final changes = <String>[];
    for (final rewrite in [
      rewriteContact(best.text),
      rewriteUrl(best.text, anyCase: caseInsensitivePath),
      rewritePhone(best.text),
    ].nonNulls) {
      final code = encoder.encode(rewrite.text);
      if (code.version <= best.code.version) {
        best = (text: rewrite.text, code: code);
        changes.add(rewrite.change);
      }
    }
    return QrPayloadSuggestion(
      original: text,
      text: best.text,
      changes: changes,
      before: before,
      after: best.code,
      strongerLevel: best.code.version == before.version && changes.isNotEmpty
          ? _stronger(best.text, before)
          : null,
    );
  }

  EccLevel? _stronger(String text, QrCode before) {
    EccLevel? found;
    for (final level in EccLevel.values.skip(before.ecc.index + 1)) {
      try {
        QrEncoder(options: _with(options, level, before.version)).encode(text);
        found = level;
      } on EncodeException {
        break;
      }
    }
    return found;
  }
}
