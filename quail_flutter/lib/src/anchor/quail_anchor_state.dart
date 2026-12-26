import 'package:flutter/widgets.dart';
import 'package:quail_flutter/src/anchor/anchor_matrix.dart';
import 'package:quail_flutter/src/anchor/anchor_smoother.dart';
import 'package:quail_flutter/src/anchor/quail_anchor.dart';
import 'package:quail_flutter/src/scanner/preview_geometry.dart';

/// State of [QuailAnchor]: smooths the first code's corners, in frame
/// pixels, on every frame, and maps them into the view when it builds.
final class QuailAnchorState extends State<QuailAnchor> {
  late final AnchorSmoother _smoother = AnchorSmoother(
    smoothing: widget.smoothing,
  );

  /// The smoothed corners in frame pixels, or null when no code is shown.
  List<Offset>? get corners => _smoother.corners;

  @override
  void initState() {
    super.initState();
    widget.frames.addListener(_onFrame);
  }

  @override
  void didUpdateWidget(QuailAnchor oldWidget) {
    super.didUpdateWidget(oldWidget);
    oldWidget.frames.removeListener(_onFrame);
    widget.frames.addListener(_onFrame);
  }

  @override
  void dispose() {
    widget.frames.removeListener(_onFrame);
    super.dispose();
  }

  void _onFrame() {
    final code = widget.frames.value?.results
        .where((r) => r.isValid && r.corners.length == 4)
        .firstOrNull;
    setState(
      () => _smoother.add(
        code == null
            ? null
            : [for (final p in code.corners) Offset(p.x * 1.0, p.y * 1.0)],
      ),
    );
  }

  Widget _place(PreviewGeometry g, Size view, List<Offset> c) {
    final v = g.viewport(view, fit: widget.fit);
    final q = [for (final p in c) v.toView(p.dx, p.dy)];
    final at = [for (final p in q) Offset(p.x, p.y)];
    final flip = g.mirrored;
    return Transform(
      transform: anchorMatrix(
        flip ? [at[1], at[0], at[3], at[2]] : at,
        widget.size,
      ),
      child: SizedBox.fromSize(size: widget.size, child: widget.child),
    );
  }

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<PreviewGeometry?>(
        valueListenable: widget.geometry,
        builder: (context, g, _) => LayoutBuilder(
          builder: (context, box) {
            final c = corners;
            return Stack(
              alignment: Alignment.topLeft,
              children: [
                if (g != null && c != null)
                  Positioned(left: 0, top: 0, child: _place(g, box.biggest, c)),
              ],
            );
          },
        ),
      );
}
