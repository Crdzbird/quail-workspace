import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/damage_painter.dart';

const String _text = 'https://example.com/ticket/0042';

QrCode _code(EccLevel ecc) => QrEncoder(
  options: EncodeOptions(
    ecc: ecc,
    minVersion: 5,
    maxVersion: 5,
    boostEcc: false,
  ),
).encode(_text);

Future<String> _scratch(EccLevel ecc) async {
  await Future<void>.delayed(const Duration(milliseconds: 50));
  final r = scratchTest(_code(ecc), _text, trials: 5, spareFinders: true);
  return 'survives ${(r.mean * 100).toStringAsFixed(1)}% of modules covered';
}

Widget _panel(EccLevel ecc) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    SizedBox.square(
      dimension: 180,
      child: CustomPaint(painter: DamagePainter(QrDamageMap.of(_code(ecc)))),
    ),
    const SizedBox(height: 4),
    Text('level ${ecc.name}'),
    FutureBuilder<String>(
      future: _scratch(ecc),
      builder: (_, s) => Text(s.data ?? 'scratching...'),
    ),
  ],
);

/// Damage maps of the same payload at low and high correction, and how
/// much scratching each survives with its finders spared.
Widget damageDemo() => Wrap(
  spacing: 24,
  runSpacing: 16,
  children: [_panel(EccLevel.low), _panel(EccLevel.high)],
);
