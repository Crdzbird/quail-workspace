import 'package:flutter/widgets.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scanner/preview_geometry.dart';
import 'package:quail_flutter/src/scanner/scanner_capabilities.dart';
import 'package:quail_flutter/src/scanner/scanner_controller.dart';

/// Tap to focus and pinch to zoom over the preview (ADR 0020), when the
/// source offers them, and one-finger drags of a [movable] window. One
/// recognizer handles all three, so they never compete.
final class GestureLayer extends StatefulWidget {
  /// Creates the layer.
  const factory({
    required ScannerController controller,
    required PreviewGeometry geometry,
    required QrFit fit,
    Rect? movable,
    ValueChanged<Rect>? onMoved,
    Key? key,
  }) = GestureLayer._;

  const new _({
    required this.controller,
    required this.geometry,
    required this.fit,
    this.movable,
    this.onMoved,
    super.key,
  });

  /// The scanner.
  final ScannerController controller;

  /// The preview's geometry.
  final PreviewGeometry geometry;

  /// How the preview fills the view.
  final QrFit fit;

  /// The window bounds a one-finger drag moves, if draggable.
  final Rect? movable;

  /// Called with the moved window.
  final ValueChanged<Rect>? onMoved;

  @override
  State<GestureLayer> createState() => GestureLayerState();
}

/// State of [GestureLayer]: the zoom when a pinch started and whether a
/// drag started on the window.
final class GestureLayerState extends State<GestureLayer> {
  double _base = 1;
  bool _dragging = false;

  void _start(ScaleStartDetails d) {
    _base = widget.controller.zoom?.zoom ?? 1;
    _dragging = widget.movable?.contains(d.localFocalPoint) ?? false;
  }

  Future<void> _update(ScaleUpdateDetails d) async {
    final window = widget.movable;
    if (d.pointerCount > 1) {
      await widget.controller.zoom?.setZoom(_base * d.scale);
      return;
    }
    if (_dragging && window != null) {
      widget.onMoved?.call(window.shift(d.focalPointDelta));
    }
  }

  Future<void> _focus(Offset at, Size size) async {
    final focus = widget.controller.focus;
    final up = widget.geometry.upright;
    final view = QrViewport(
      imageWidth: up.width.round(),
      imageHeight: up.height.round(),
      viewWidth: size.width,
      viewHeight: size.height,
      fit: widget.fit,
    );
    final p = view.toImage(at.dx, at.dy);
    await focus?.focusAt(
      (p.x / up.width).clamp(0, 1),
      (p.y / up.height).clamp(0, 1),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (d) => _focus(d.localPosition, box.biggest),
      onScaleStart: _start,
      onScaleUpdate: _update,
    ),
  );
}
