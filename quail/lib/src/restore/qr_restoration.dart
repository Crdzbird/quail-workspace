import 'package:meta/meta.dart';
import 'package:quail/src/reference/qr_code.dart';

/// A clean replacement rebuilt from a photo of a damaged code (ADR 0087):
/// the code, what it says, and the modules the photo showed differently.
@immutable
final class QrRestoration {
  /// Creates a restoration.
  const factory({
    required QrCode code,
    required String? text,
    required List<({int x, int y})> damaged,
    required int tried,
  }) = QrRestoration._;

  const new _({
    required this.code,
    required this.text,
    required this.damaged,
    required this.tried,
  });

  /// The replacement: the read version, level and mask, and the encoding
  /// that best matches the photo, module for module.
  final QrCode code;

  /// The payload as text, or null when it is not text.
  final String? text;

  /// Modules whose colour in the photo differs from [code]: the damage,
  /// plus any module the encoding got wrong.
  final List<({int x, int y})> damaged;

  /// How many distinct encodings of the payload were compared with the
  /// photo.
  final int tried;

  /// Share of the symbol's modules in [damaged].
  double get damagedShare => damaged.length / (code.size * code.size);
}
