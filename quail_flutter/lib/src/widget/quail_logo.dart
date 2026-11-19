import 'package:flutter/painting.dart';
import 'package:quail/quail.dart';

/// A logo image placed by the error-correction-aware solver (R5).
final class QuailLogo {
  /// Creates a logo of [image] laid out by [spec].
  const factory({
    required ImageProvider image,
    required QrLogo spec,
    bool autoRaiseEcc,
  }) = QuailLogo._;

  const new _({
    required this.image,
    required this.spec,
    this.autoRaiseEcc = true,
  });

  /// The logo artwork.
  final ImageProvider image;

  /// Size, shape, padding, centre and budget.
  final QrLogo spec;

  /// Raise the error correction level until the logo fits before shrinking
  /// it.
  final bool autoRaiseEcc;
}
