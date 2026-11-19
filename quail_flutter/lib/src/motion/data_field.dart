import 'dart:ui';

import 'package:quail_flutter/src/motion/fade_paint.dart';
import 'package:quail_flutter/src/motion/field_paint.dart';

/// The data layer during a transition: per-module fields from the shader,
/// masking or drawing modules (ADR 0016).
final class DataField {
  /// Creates the data layer of a transition.
  factory({
    required bool shapeMode,
    required Path? fromPath,
    required Path? toPath,
    required Rect toBounds,
    required Paint fill,
    required Paint fromFill,
    required FadePaint? recolor,
  }) = DataField._;

  new _({
    required this.shapeMode,
    required this.fromPath,
    required this.toPath,
    required this.toBounds,
    required this.fill,
    required this.fromFill,
    required this.recolor,
  });

  /// Whether the shader draws module shapes (true) or masks paths (false).
  final bool shapeMode;

  /// The old data path, used in mask mode.
  final Path? fromPath;

  /// The new data path, used in mask mode.
  final Path? toPath;

  /// Bounds of the new scene in its units.
  final Rect toBounds;

  /// The old brush: `srcIn` over the fields in shape mode, plain over the
  /// new path in mask mode.
  final Paint fill;

  /// The old brush for the old path in mask mode.
  final Paint fromFill;

  /// The new brush drawn `srcATop` when the brushes differ.
  final FadePaint? recolor;

  /// The old scene's field, once prepared.
  FieldPaint? fromField;

  /// The new scene's field, once prepared; until then nothing is painted.
  FieldPaint? toField;

  final Paint _plus = Paint()..blendMode = BlendMode.plus;

  /// Paints the data layer at progress [t]; [pixels] are the sizes of a
  /// device pixel in the old and new scenes' units.
  void paint(
    Canvas canvas,
    Rect area,
    Offset fs,
    Offset ts,
    double t,
    (double, double) pixels,
  ) {
    final to = toField;
    if (to == null) {
      return;
    }
    final from = fromField?..update(t, pixels.$1);
    to.update(t, pixels.$2);
    canvas.saveLayer(area, Paint());
    if (from != null) {
      _field(canvas..saveLayer(area, Paint()), fs, fromPath, fromFill, from);
    }
    _field(canvas..saveLayer(area, _plus), ts, toPath, fill, to);
    canvas.scale(ts.dx, ts.dy);
    if (shapeMode) {
      canvas.drawRect(toBounds, fill);
    }
    final brush = recolor;
    if (brush != null) {
      canvas.drawRect(toBounds, brush.at(t));
    }
    canvas.restore();
  }

  void _field(Canvas c, Offset s, Path? path, Paint brush, FieldPaint f) {
    c.scale(s.dx, s.dy);
    if (!shapeMode && path != null) {
      c.drawPath(path, brush);
    }
    f.draw(c);
    c.restore();
  }
}
