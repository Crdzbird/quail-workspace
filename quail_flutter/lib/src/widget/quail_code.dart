import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/contrast/qr_contrast_guard.dart';
import 'package:quail_flutter/src/motion/quail_motion.dart';
import 'package:quail_flutter/src/widget/quail_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';
import 'package:quail_flutter/src/widget/quail_code_state.dart';
import 'package:quail_flutter/src/widget/quail_logo.dart';

/// Paints [data] as a styled QR code (R3, R4, R5, R8, R9, R12).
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
    QuailBackground background,
    QuailLogo? logo,
    QuailMotion? motion,
    String? semanticsLabel,
    bool hideDataFromSemantics,
    QrContrastGuard contrast,
    bool buildInBackground,
    Widget Function(BuildContext context, Object error)? errorBuilder,
  }) = QuailCode._;

  const new _({
    required this.data,
    super.key,
    this.encodeOptions = const EncodeOptions(),
    this.style = const QrStyle(),
    this.brushes = const QuailBrushes(),
    this.background = const QuailBackground(),
    this.logo,
    this.motion,
    this.semanticsLabel,
    this.hideDataFromSemantics = false,
    this.contrast = const QrContrastGuard(),
    this.buildInBackground = true,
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
  final QuailBackground background;

  /// Optional logo placed by the error correction budget.
  final QuailLogo? logo;

  /// Transitions and reveal animation; null paints changes at once.
  final QuailMotion? motion;

  /// Accessible label; defaults to "QR code: [data]".
  final String? semanticsLabel;

  /// Use "QR code" as the label so screen readers do not read the payload.
  final bool hideDataFromSemantics;

  /// Contrast guard settings.
  final QrContrastGuard contrast;

  /// Build payloads of `backgroundBuildBytes` or more off the UI isolate;
  /// the previous code stays on screen meanwhile.
  final bool buildInBackground;

  /// Builds a replacement when the data cannot be encoded.
  final Widget Function(BuildContext context, Object error)? errorBuilder;

  /// The label announced by screen readers.
  String get label =>
      semanticsLabel ?? (hideDataFromSemantics ? 'QR code' : 'QR code: $data');

  @override
  State<QuailCode> createState() => QuailCodeState();
}
