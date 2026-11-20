import 'package:quail/quail.dart';

const ModuleStyle _dots = ModuleStyle(shape: ModuleShape.circle, scale: 0.85);

/// The kit's codes: id, label, level, style, foreground and background.
final List<(String, String, EccLevel, QrStyle, int, int)> kitCodes =
    <(String, String, EccLevel, QrStyle, int, int)>[
      (
        'P01',
        'plain squares',
        EccLevel.medium,
        const QrStyle(),
        0xFF000000,
        0xFFFFFFFF,
      ),
      (
        'P02',
        'dots, circle eyes',
        EccLevel.quartile,
        const QrStyle(
          data: _dots,
          finderFrame: EyeStyle(shape: EyeShape.circle),
          finderBall: EyeStyle(shape: EyeShape.circle),
        ),
        0xFF000000,
        0xFFFFFFFF,
      ),
      (
        'P03',
        'liquid, rounded eyes',
        EccLevel.medium,
        const QrStyle(
          data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5),
          finderFrame: EyeStyle(
            shape: EyeShape.rounded,
            radii: CornerRadii(
              topLeft: 2,
              topRight: 2,
              bottomRight: 2,
              bottomLeft: 2,
            ),
          ),
        ),
        0xFF000000,
        0xFFFFFFFF,
      ),
      (
        'P04',
        'squares, diamond ball',
        EccLevel.medium,
        const QrStyle(finderBall: EyeStyle(shape: EyeShape.diamond)),
        0xFF000000,
        0xFFFFFFFF,
      ),
      (
        'P05',
        'dotted eyes drawn as data, long',
        EccLevel.high,
        const QrStyle(
          data: ModuleStyle(shape: ModuleShape.circle, scale: 0.8),
          finderFrame: EyeStyle(shape: EyeShape.asData),
          finderBall: EyeStyle(shape: EyeShape.asData),
        ),
        0xFF000000,
        0xFFFFFFFF,
      ),
      (
        'P06',
        'logo, level H',
        EccLevel.high,
        const QrStyle(),
        0xFF000000,
        0xFFFFFFFF,
      ),
      (
        'P07',
        'navy on cream',
        EccLevel.quartile,
        const QrStyle(
          data: ModuleStyle(shape: ModuleShape.rounded, radius: 0.3),
        ),
        0xFF1A237E,
        0xFFFFF8E1,
      ),
      (
        'P08',
        'light on dark',
        EccLevel.medium,
        const QrStyle(),
        0xFFF5F5F5,
        0xFF212121,
      ),
    ];

/// The payload of code [id].
String kitPayload(String id) => id == 'P05'
    ? 'https://example.com/quail/photo/$id?long=${'quail-' * 40}end'
    : 'https://example.com/quail/photo/$id';
