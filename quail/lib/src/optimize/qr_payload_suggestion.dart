import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/qr_code.dart';

/// What `QrPayloadOptimizer` found for a payload (ADR 0039).
final class QrPayloadSuggestion {
  /// Creates a suggestion.
  const factory({
    required String original,
    required String text,
    required List<String> changes,
    required QrCode before,
    required QrCode after,
    EccLevel? strongerLevel,
  }) = QrPayloadSuggestion._;

  const new _({
    required this.original,
    required this.text,
    required this.changes,
    required this.before,
    required this.after,
    this.strongerLevel,
  });

  /// The payload as given.
  final String original;

  /// The payload to encode instead: the same meaning, never a larger code.
  final String text;

  /// What was rewritten, in words; empty when nothing helped.
  final List<String> changes;

  /// The code of [original].
  final QrCode before;

  /// The code of [text].
  final QrCode after;

  /// A stronger error correction level [text] fits at the original
  /// version, when the saving is too small to drop a version.
  final EccLevel? strongerLevel;

  /// Whether [text] makes a smaller code.
  bool get smaller => after.version < before.version;

  /// Modules the smaller code saves.
  int get modulesSaved => before.size * before.size - after.size * after.size;
}
