import 'package:quail/quail.dart';

const EyeStyle _squircle = EyeStyle(shape: EyeShape.squircle);
const EyeStyle _rounded = EyeStyle(
  shape: EyeShape.rounded,
  radii: CornerRadii(
    topLeft: 1.5,
    topRight: 1.5,
    bottomRight: 1.5,
    bottomLeft: 1.5,
  ),
);
const EyeStyle _ball = EyeStyle(
  shape: EyeShape.rounded,
  radii: CornerRadii(
    topLeft: 0.75,
    topRight: 0.75,
    bottomRight: 0.75,
    bottomLeft: 0.75,
  ),
);

/// The shapes of the presets, by name, each inside the safe envelope.
const Map<String, QrStyle> presetStyles = {
  'classic': QrStyle(),
  'rounded': QrStyle(
    data: ModuleStyle(shape: ModuleShape.rounded, scale: 0.92, radius: 0.3),
    finderFrame: _rounded,
    finderBall: _ball,
  ),
  'dots': QrStyle(
    data: ModuleStyle(shape: ModuleShape.circle, scale: 0.88),
    finderFrame: _squircle,
    finderBall: EyeStyle(shape: EyeShape.circle),
  ),
  'liquid': QrStyle(
    data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5),
    finderFrame: _rounded,
    finderBall: _ball,
  ),
  'connected': QrStyle(
    data: ModuleStyle(shape: ModuleShape.connected, radius: 0.35),
    finderFrame: _squircle,
    finderBall: _squircle,
  ),
  'diamonds': QrStyle(data: ModuleStyle(shape: ModuleShape.diamond)),
  'bars': QrStyle(
    data: ModuleStyle(
      shape: ModuleShape.barsHorizontal,
      scale: 0.8,
      radius: 0.4,
    ),
    finderFrame: _rounded,
    finderBall: _ball,
  ),
  'columns': QrStyle(
    data: ModuleStyle(shape: ModuleShape.barsVertical, scale: 0.8, radius: 0.4),
    finderFrame: _squircle,
    finderBall: _squircle,
  ),
  'chain': QrStyle(
    data: ModuleStyle(shape: ModuleShape.chain, scale: 0.7),
    finderFrame: _rounded,
    finderBall: _ball,
  ),
  'squircle': QrStyle(
    data: ModuleStyle(shape: ModuleShape.rounded, scale: 0.96, radius: 0.45),
    finderFrame: _squircle,
    finderBall: _squircle,
  ),
};
