import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/contrast/contrast_report.dart';
import 'package:quail_flutter/src/widget/qr_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';
import 'package:quail_flutter/src/widget/quail_code_state.dart';
import 'package:quail_flutter/src/widget/quail_logo.dart';

/// Paints [data] as a styled QR code (R3, R4, R5, R9, R12).
///
/// Geometry is built by the C++ core once per change of data, options,
/// style or logo and cached as paths; repaints only fill those paths.
final class QuailCode extends StatefulWidget {
  /// Creates a code widget.
  const factory({
    required String data,
    Key? key,
    EncodeOptions encodeOptions,
    QrStyle style,
    QuailBrushes brushes,
    QrBackground background,
    QuailLogo? logo,
    String? semanticsLabel,
    bool hideDataFromSemantics,
    double contrastThreshold,
    bool adjustContrast,
    ValueChanged<QrContrastReport>? onContrastReport,
    Widget Function(BuildContext context, Object error)? errorBuilder,
  }) = QuailCode._;

  const new _({
    required this.data,
    super.key,
    this.encodeOptions = const EncodeOptions(),
    this.style = const QrStyle(),
    this.brushes = const QuailBrushes(),
    this.background = const QrBackground(),
    this.logo,
    this.semanticsLabel,
    this.hideDataFromSemantics = false,
    this.contrastThreshold = 3,
    this.adjustContrast = true,
    this.onContrastReport,
    this.errorBuilder,
  });

  /// The text to encode.
  final String data;

  /// Level, version range, mask and ECI options.
  final EncodeOptions encodeOptions;

  /// Shapes of modules, eyes and silhouette.
  final QrStyle style;

  /// Fill of each layer.
  final QuailBrushes brushes;

  /// What sits behind the code.
  final QrBackground background;

  /// Optional logo placed by the error correction budget.
  final QuailLogo? logo;

  /// Accessible label; defaults to "QR code: [data]".
  final String? semanticsLabel;

  /// Use "QR code" as the label so screen readers do not read the payload.
  final bool hideDataFromSemantics;

  /// Contrast ratio the guard asks for (WCAG, 1 to 21).
  final double contrastThreshold;

  /// Lay a white veil over an image background that is too dark.
  final bool adjustContrast;

  /// Receives the contrast guard's report after each change.
  final ValueChanged<QrContrastReport>? onContrastReport;

  /// Builds a replacement when the data cannot be encoded.
  final Widget Function(BuildContext context, Object error)? errorBuilder;

  /// The label announced by screen readers.
  String get label =>
      semanticsLabel ?? (hideDataFromSemantics ? 'QR code' : 'QR code: $data');

  @override
  State<QuailCode> createState() => QuailCodeState();
}
