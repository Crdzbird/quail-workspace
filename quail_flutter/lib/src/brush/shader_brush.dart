import 'dart:ui';

import 'package:quail_flutter/src/brush/qr_brush.dart';

/// Fills a layer with any [Shader], for example a `FragmentShader` from a
/// `FragmentProgram`, built for the code's bounds.
final class ShaderBrush implements QrBrush {
  /// Creates a brush that calls [build] for the bounds of each paint.
  const factory(Shader Function(Rect bounds) build) = ShaderBrush._;

  const new _(this.build);

  /// Builds the shader for the given bounds.
  final Shader Function(Rect bounds) build;

  @override
  Paint toPaint(Rect bounds) => Paint()..shader = build(bounds);

  @override
  List<Color> get colors => const [];
}
