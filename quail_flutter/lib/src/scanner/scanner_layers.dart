import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/scanner/layer_stack.dart';
import 'package:quail_flutter/src/scanner/preview_geometry.dart';
import 'package:quail_flutter/src/scanner/preview_source.dart';
import 'package:quail_flutter/src/scanner/quail_scanner.dart';

/// The running scanner's stack (ADR 0020): preview, gestures, overlays,
/// the draggable window, the result announcement and the controls.
final class ScannerLayers extends StatelessWidget {
  /// Creates the stack for [scanner].
  const factory({
    required QuailScanner scanner,
    required Animation<double> phase,
    required Animation<double> success,
    required bool motion,
    required ValueChanged<Rect> onMoved,
    required String announced,
    Rect? moved,
    Key? key,
  }) = ScannerLayers._;

  const new _({
    required this.scanner,
    required this.phase,
    required this.success,
    required this.motion,
    required this.onMoved,
    required this.announced,
    this.moved,
    super.key,
  });

  /// The scanner's settings.
  final QuailScanner scanner;

  /// The repeating overlay animation.
  final Animation<double> phase;

  /// Progress since the last confirmed code.
  final Animation<double> success;

  /// Whether overlays may move.
  final bool motion;

  /// Called when the user drags the window.
  final ValueChanged<Rect> onMoved;

  /// The text of the last result, for screen readers.
  final String announced;

  /// Where the user moved the window, if anywhere.
  final Rect? moved;

  @override
  Widget build(BuildContext context) {
    final source = scanner.controller.source;
    if (source is! PreviewSource) {
      return const SizedBox.expand();
    }
    return ValueListenableBuilder<PreviewGeometry?>(
      valueListenable: source.geometry,
      builder: (context, g, _) => g == null
          ? const SizedBox.expand()
          : LayoutBuilder(
              builder: (context, box) =>
                  layerStack(context, this, source, g, box.biggest),
            ),
    );
  }
}
