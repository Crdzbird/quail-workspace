import 'package:quail/quail.dart';

/// The eight hues of fingerprint art in degrees, by name, chosen to stay
/// apart after darkening for contrast (ADR 0066).
const List<(String, double)> fingerprintHues = [
  ('red', 0),
  ('orange', 28),
  ('olive', 60),
  ('green', 125),
  ('teal', 180),
  ('blue', 220),
  ('violet', 270),
  ('magenta', 320),
];

/// Steps through [fingerprintHues] from the main hue to the second
/// colour; never a neighbour, so the two always differ.
const List<int> fingerprintAccents = [2, 3, 5, 6];

/// The eight module shapes of fingerprint art, as the presets draw them.
const List<(String, ModuleStyle)> fingerprintModules = [
  (
    'rounded',
    ModuleStyle(shape: ModuleShape.rounded, scale: 0.92, radius: 0.3),
  ),
  ('dots', ModuleStyle(shape: ModuleShape.circle, scale: 0.88)),
  ('liquid', ModuleStyle(shape: ModuleShape.liquid, radius: 0.5)),
  ('connected', ModuleStyle(shape: ModuleShape.connected, radius: 0.35)),
  ('diamonds', ModuleStyle(shape: ModuleShape.diamond)),
  (
    'bars',
    ModuleStyle(shape: ModuleShape.barsHorizontal, scale: 0.8, radius: 0.4),
  ),
  (
    'columns',
    ModuleStyle(shape: ModuleShape.barsVertical, scale: 0.8, radius: 0.4),
  ),
  ('chain', ModuleStyle(shape: ModuleShape.chain, scale: 0.7)),
];

const CornerRadii _frame = CornerRadii(
  topLeft: 1.5,
  topRight: 1.5,
  bottomRight: 1.5,
  bottomLeft: 1.5,
);

const CornerRadii _ball = CornerRadii(
  topLeft: 0.75,
  topRight: 0.75,
  bottomRight: 0.75,
  bottomLeft: 0.75,
);

/// The four eyes of fingerprint art: frame and ball.
const List<(String, EyeStyle, EyeStyle)> fingerprintEyes = [
  ('square eyes', EyeStyle(), EyeStyle()),
  ('square eyes, round pupils', EyeStyle(), EyeStyle(shape: EyeShape.circle)),
  (
    'rounded eyes',
    EyeStyle(shape: EyeShape.rounded, radii: _frame),
    EyeStyle(shape: EyeShape.rounded, radii: _ball),
  ),
  (
    'squircle eyes, round pupils',
    EyeStyle(shape: EyeShape.squircle),
    EyeStyle(shape: EyeShape.circle),
  ),
];

/// The four ways the two colours run: across, down, corner to corner
/// and from the centre out.
const List<String> fingerprintPatterns = [
  'across',
  'down',
  'diagonal',
  'radial',
];
