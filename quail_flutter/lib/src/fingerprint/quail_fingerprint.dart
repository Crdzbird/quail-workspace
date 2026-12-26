import 'package:flutter/foundation.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/widget/quail_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';

/// A look drawn from a hash of the payload by `fingerprintArt` (ADR
/// 0066): the same payload always gets it, and other payloads almost
/// always get another, so a swapped code stands out. A hint for people,
/// not a security check.
@immutable
final class QuailFingerprint {
  /// Creates a fingerprint look.
  const factory({
    required String data,
    required int hash,
    required int bits,
    required List<String> features,
    required QrStyle style,
    required QuailBrushes brushes,
    required QuailBackground background,
  }) = QuailFingerprint._;

  const new _({
    required this.data,
    required this.hash,
    required this.bits,
    required this.features,
    required this.style,
    required this.brushes,
    required this.background,
  });

  /// The payload.
  final String data;

  /// The 32-bit hash of the payload and salt.
  final int hash;

  /// The 12 bits of [hash] the look shows, 0 to 4095.
  final int bits;

  /// The look in words: main colour, second colour, module shape, eyes
  /// and how the colours run, such as `teal`, `violet`, `dots`.
  final List<String> features;

  /// The shapes.
  final QrStyle style;

  /// The colours of the modules.
  final QuailBrushes brushes;

  /// The ground.
  final QuailBackground background;

  /// The code of [data] in this look.
  QuailCode code() => QuailCode(
    data: data,
    style: style,
    brushes: brushes,
    background: background,
  );
}
