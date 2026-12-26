import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scanner/overlay/code_outline.dart';
import 'package:quail_flutter/src/scanner/overlay/corner_brackets.dart';
import 'package:quail_flutter/src/scanner/overlay/dim_outside.dart';
import 'package:quail_flutter/src/scanner/overlay/scan_line.dart';
import 'package:quail_flutter/src/scanner/overlay/scanner_overlay.dart';
import 'package:quail_flutter/src/scanner/overlay/success_morph.dart';
import 'package:quail_flutter/src/scanner/quail_scanner_state.dart';
import 'package:quail_flutter/src/scanner/scan_window.dart';
import 'package:quail_flutter/src/scanner/scanner_controller.dart';
import 'package:quail_flutter/src/scanner/scanner_feedback.dart';
import 'package:quail_flutter/src/scanner/scanner_state.dart';
import 'package:quail_flutter/src/scanner/strings/scanner_strings.dart';

/// A camera scanner built from replaceable layers (R21, ADR 0020): the
/// source's preview, a scan window, [overlays], [feedback], controls and
/// state views. Everything it does is also available headless on the
/// [controller].
final class QuailScanner extends StatefulWidget {
  /// Creates a scanner over [controller].
  const factory({
    required ScannerController controller,
    ScanWindow window,
    QrFit fit,
    List<ScannerOverlay> overlays,
    ScannerFeedback feedback,
    void Function(TrackedCode code)? onDetect,
    Future<Uint8List?> Function()? onPickImage,
    Widget Function(BuildContext context, ScannerState state)? stateBuilder,
    WidgetBuilder? controlsBuilder,
    bool autoStart,
    ScannerStrings? strings,
    Key? key,
  }) = QuailScanner._;

  const new _({
    required this.controller,
    this.window = const ScanWindow(),
    this.fit = QrFit.cover,
    this.overlays = defaultOverlays,
    this.feedback = const ScannerFeedback(),
    this.onDetect,
    this.onPickImage,
    this.stateBuilder,
    this.controlsBuilder,
    this.autoStart = true,
    this.strings,
    super.key,
  });

  /// The overlays used when none are given.
  static const List<ScannerOverlay> defaultOverlays = [
    DimOutside(),
    CornerBrackets(),
    ScanLine(),
    CodeOutline(),
    SuccessMorph(),
  ];

  /// Runs the scan.
  final ScannerController controller;

  /// The part of the preview that is read.
  final ScanWindow window;

  /// How the preview fills the widget.
  final QrFit fit;

  /// Layers drawn over the preview, in order.
  final List<ScannerOverlay> overlays;

  /// What happens on a confirmed code.
  final ScannerFeedback feedback;

  /// Called with each confirmed code.
  final void Function(TrackedCode code)? onDetect;

  /// Picks an image to read instead (for example with `image_picker`);
  /// also offered when there is no camera.
  final Future<Uint8List?> Function()? onPickImage;

  /// Replaces the views for states without a preview.
  final Widget Function(BuildContext context, ScannerState state)? stateBuilder;

  /// Replaces the default controls; return an empty widget for none.
  final WidgetBuilder? controlsBuilder;

  /// Whether to start the controller when the widget appears.
  final bool autoStart;

  @override
  State<QuailScanner> createState() => QuailScannerState();

  /// Lines shown and spoken, or null for the app's locale (ADR 0036).
  final ScannerStrings? strings;
}
