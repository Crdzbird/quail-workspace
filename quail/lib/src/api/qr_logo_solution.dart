import 'dart:typed_data';

import 'package:quail/src/api/logo_verdict.dart';

/// The solver's answer for a logo on a code.
final class QrLogoSolution {
  /// Creates a solution.
  const factory({
    required LogoVerdict verdict,
    required Uint8List hidden,
    required int worstAffected,
    required int allowed,
    required double maxWidth,
    required double maxHeight,
    required int keptAlignment,
  }) = QrLogoSolution._;

  const new _({
    required this.verdict,
    required this.hidden,
    required this.worstAffected,
    required this.allowed,
    required this.maxWidth,
    required this.maxHeight,
    required this.keptAlignment,
  });

  /// Whether the logo fits.
  final LogoVerdict verdict;

  /// Excavation mask (one byte per module) when it fits, otherwise empty.
  /// Pass it to `QrRenderer.geometry`.
  final Uint8List hidden;

  /// Most codewords touched in one block.
  final int worstAffected;

  /// Codewords allowed per block.
  final int allowed;

  /// Largest width in modules that fits at the same centre and aspect.
  final double maxWidth;

  /// Height in modules matching [maxWidth].
  final double maxHeight;

  /// Alignment pattern modules kept visible under the logo.
  final int keptAlignment;

  /// Whether the logo fits.
  bool get fits => verdict == LogoVerdict.fits;
}
