import 'package:flutter/painting.dart';
import 'package:quail/quail.dart';

/// A logo image placed by the error-correction-aware solver (R5).
final class QuailLogo {
  /// Creates a logo of [image] laid out by [spec].
  const factory({
    required ImageProvider image,
    required QrLogo spec,
    bool autoRaiseEcc,
    bool followArtwork,
    bool tint,
  }) = QuailLogo._;

  const new _({
    required this.image,
    required this.spec,
    this.autoRaiseEcc = true,
    this.followArtwork = true,
    this.tint = false,
  });

  /// The logo artwork.
  final ImageProvider image;

  /// Size, shape, padding, centre and budget.
  final QrLogo spec;

  /// Raise the error correction level until the logo fits before shrinking
  /// it.
  final bool autoRaiseEcc;

  /// Clear only the modules around the visible part of [image], so the
  /// code wraps the artwork (ADR 0031). Until the image is decoded, and
  /// when false, the whole shape of [spec] is cleared.
  final bool followArtwork;

  /// Paint the artwork in the data brush, keeping only its alpha, so a
  /// one-colour logo takes the code's colour or gradient.
  final bool tint;
}
