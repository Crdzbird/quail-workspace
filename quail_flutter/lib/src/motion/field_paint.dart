import 'dart:ui';

import 'package:quail_flutter/src/motion/qr_module_effect.dart';
import 'package:quail_flutter/src/motion/sdf_shape.dart';

const SdfShape _fullCell = (kind: 0, half: 512, radius: 0, bleed: 1);

/// One draw of the module field shader: its uniforms, sampler and paint.
/// Everything but the progress and pixel size is set once (ADR 0016).
final class FieldPaint {
  /// Creates the paint of a field over [cells] modules per side whose first
  /// module sits at [origin] in units, drawn with [blendMode].
  factory({
    required FragmentProgram program,
    required Image state,
    required int cells,
    required Offset origin,
    required QrModuleEffect effect,
    required bool entering,
    required BlendMode blendMode,
    SdfShape? shapeA,
    SdfShape? shapeB,
  }) {
    final shader = program.fragmentShader()..setImageSampler(0, state);
    final a = shapeA ?? _fullCell;
    final b = shapeB ?? a;
    final direction = entering ? 1.0 : -1.0;
    final shaped = shapeA == null ? 0.0 : 1.0;
    final morph = identical(a, b) ? 0.0 : 1.0;
    final values = <double>[
      origin.dx,
      origin.dy,
      cells.toDouble(),
      1,
      0,
      effect.spread,
      effect.floor,
      direction,
      effect.order.index.toDouble(),
      effect.look.index.toDouble(),
      effect.easing.index.toDouble(),
      shaped,
      (effect.focus.x + 1) / 2,
      (effect.focus.y + 1) / 2,
      effect.direction.x,
      effect.direction.y,
      a.kind,
      a.half,
      a.radius,
      a.bleed,
      b.kind,
      b.half,
      b.radius,
      b.bleed,
      morph,
    ];
    for (var i = 0; i < values.length; i++) {
      shader.setFloat(i, values[i]);
    }
    return FieldPaint._(
      shader,
      Paint()
        ..shader = shader
        ..blendMode = blendMode,
      Rect.fromLTWH(
        origin.dx,
        origin.dy,
        cells * 1024,
        cells * 1024,
      ).inflate(1024),
    );
  }

  new _(this.shader, this.paint, this.rect);

  /// The shader.
  final FragmentShader shader;

  /// The paint that carries [shader].
  final Paint paint;

  /// The symbol's area plus one module, in units, where the field is
  /// drawn; edge pixels take the nearest edge module.
  final Rect rect;

  /// Sets the global [progress] and the size of a device [pixel] in units.
  void update(double progress, double pixel) {
    shader
      ..setFloat(3, pixel)
      ..setFloat(4, progress);
  }

  /// Draws the field on [canvas], already scaled to scene units.
  void draw(Canvas canvas) => canvas.drawRect(rect, paint);
}
