import 'package:quail/src/analyzer/qr_scannability_report.dart';
import 'package:quail/src/api/qr_logo.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/random/qr_color_scheme.dart';
import 'package:quail/src/reference/encode_options.dart';

/// A random look for one payload (ADR 0027): everything needed to draw the
/// code, and what the analyzer and the safe envelope make of it.
final class QrRandomLook {
  /// Creates a look.
  const factory({
    required int seed,
    required QrStyle style,
    required QrColorScheme colors,
    required EncodeOptions encodeOptions,
    required QrScannabilityReport report,
    required bool inside,
    QrLogo? logo,
  }) = QrRandomLook._;

  const new _({
    required this.seed,
    required this.style,
    required this.colors,
    required this.encodeOptions,
    required this.report,
    required this.inside,
    this.logo,
  });

  /// The seed that produced this look; the scannable mode may have moved
  /// past the seed asked for.
  final int seed;

  /// Shapes, outline and decoration.
  final QrStyle style;

  /// Colours.
  final QrColorScheme colors;

  /// How to encode the payload, sized so the logo fits at its share.
  final EncodeOptions encodeOptions;

  /// The analyzer's report on the encoded code with this look.
  final QrScannabilityReport report;

  /// Whether the look is inside the safe envelope.
  final bool inside;

  /// The logo's size and shape, when one was asked for.
  final QrLogo? logo;
}
