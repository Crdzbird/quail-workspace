import 'dart:io';

import 'package:quail/quail.dart';

const _payloads = [
  'https://example.com/',
  'https://example.com/products/2026/random-looks?campaign=autumn&id=1234',
  'WIFI:T:WPA;S:quail-lab;P:correct horse battery staple;;',
  'Hello, quail!',
];

EyeStyle _e(EyeShape s) => EyeStyle(shape: s);

EyeStyle _leaf(double r) =>
    EyeStyle(shape: EyeShape.rounded, radii: CornerRadii.leaf(r));

const _r15 = EyeStyle(
  shape: EyeShape.rounded,
  radii: CornerRadii(
    topLeft: 1.5,
    topRight: 1.5,
    bottomRight: 1.5,
    bottomLeft: 1.5,
  ),
);

final Map<String, (EyeStyle, EyeStyle)> _looks = {
  'square / square': (_e(EyeShape.square), _e(EyeShape.square)),
  'rounded 1.5 / circle': (_r15, _e(EyeShape.circle)),
  'square / circle': (_e(EyeShape.square), _e(EyeShape.circle)),
  'square / squircle': (_e(EyeShape.square), _e(EyeShape.squircle)),
  'rounded 1.5 / squircle': (_r15, _e(EyeShape.squircle)),
  'squircle / square': (_e(EyeShape.squircle), _e(EyeShape.square)),
  'squircle / squircle': (_e(EyeShape.squircle), _e(EyeShape.squircle)),
  'squircle / circle': (_e(EyeShape.squircle), _e(EyeShape.circle)),
  'squircle / flower': (_e(EyeShape.squircle), _e(EyeShape.flower)),
  'squircle / petals': (_e(EyeShape.squircle), _e(EyeShape.petals)),
  'square / flower': (_e(EyeShape.square), _e(EyeShape.flower)),
  'square / petals': (_e(EyeShape.square), _e(EyeShape.petals)),
  'dotted / circle': (_e(EyeShape.dotted), _e(EyeShape.circle)),
  'leaf 2 / leaf 1': (_leaf(2), _leaf(1)),
};

const Map<String, ModuleStyle> _data = {
  'square 0.8': ModuleStyle(scale: 0.8),
  'circle 0.85': ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
  'bars h 0.6': ModuleStyle(shape: ModuleShape.barsHorizontal, scale: 0.6),
  'bars v 0.6': ModuleStyle(shape: ModuleShape.barsVertical, scale: 0.6),
  'chain 0.7': ModuleStyle(shape: ModuleShape.chain, scale: 0.7),
  'liquid': ModuleStyle(shape: ModuleShape.liquid, radius: 0.5),
};

/// Reads every eye look of ADR 0030 back from clean renders at 4 and 3
/// pixels per module, over six module styles, versions from 1 to 20 and
/// four payloads, with `QrVerifier` (no second chance), the guarantee of
/// the safe envelope: `dart run tool/eye_verify_eval.dart`.
void main() {
  for (final ppm in [4, 3]) {
    stdout
      ..writeln('\n$ppm pixels per module, clean\n')
      ..writeln('| Frame / ball | Read | Images | Misses by module style |')
      ..writeln('|---|---|---|---|');
    for (final MapEntry(key: name, value: (frame, ball)) in _looks.entries) {
      var n = 0;
      var ok = 0;
      final misses = <String, int>{};
      for (final MapEntry(key: dname, value: d) in _data.entries) {
        for (var v = 1; v <= 20; v++) {
          for (final (i, text) in _payloads.indexed) {
            final code = QrEncoder(
              options: EncodeOptions(minVersion: v, ecc: EccLevel.values[i]),
            ).encode(text);
            final style = QrStyle(
              data: d,
              finderFrame: frame,
              finderBall: ball,
              alignmentFrame: frame,
              alignmentBall: ball,
            );
            final g = QrRenderer(style: style).geometry(code);
            final read = QrVerifier(pixelsPerModule: ppm).verifyText(g, text);
            n++;
            ok += read.matches ? 1 : 0;
            if (!read.matches) {
              misses[dname] = (misses[dname] ?? 0) + 1;
            }
          }
        }
      }
      final list = [for (final e in misses.entries) '${e.key} ${e.value}'];
      stdout.writeln('| $name | $ok | $n | ${list.join(', ')} |');
    }
  }
}
