import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

FrameView _print({
  int dark = 0,
  int light = 255,
  double stretch = 1,
  int blots = 0,
}) {
  final code = const QrEncoder().encode('https://example.com/grade');
  final r = const QrRenderer().geometry(code).rasterize(8);
  final w = (r.width * stretch).round();
  final px = Uint8List(w * r.height);
  for (var y = 0; y < r.height; y++) {
    for (var x = 0; x < w; x++) {
      final v = r.gray[y * r.width + (x / stretch).floor()];
      px[y * w + x] = v < 128 ? dark : light;
    }
  }
  const spots = [(96, 104), (136, 120), (112, 152), (160, 168), (104, 184)];
  for (final (b, (bx, by)) in spots.take(blots).indexed) {
    for (var y = by; y < by + 16; y++) {
      for (var x = bx; x < bx + 16; x++) {
        px[y * w + x] = b.isEven ? dark : light;
      }
    }
  }
  return FrameView(pixels: px, width: w, height: r.height);
}

void main() {
  setUpAll(useCore);

  test('a clean print grades A', () {
    final g = gradePrint(_print());
    expect(g.text, 'https://example.com/grade');
    expect(g.contrast, closeTo(1, 0.01));
    expect(g.axialNonUniformity, 0);
    expect(g.patternDamage, 0);
    expect(g.overall, QrGrade.a);
  });

  test('faults lower the right grades', () {
    final grey = gradePrint(_print(dark: 90, light: 200));
    expect(grey.contrastGrade, QrGrade.c);
    final wide = gradePrint(_print(stretch: 1.1));
    expect(wide.axialNonUniformity, closeTo(0.095, 0.01));
    expect(wide.axialGrade, QrGrade.c);
    final blotted = gradePrint(_print(blots: 5));
    expect(blotted.unusedEcc, 0.5);
    expect(blotted.unusedEccGrade, QrGrade.b);
    expect(blotted.overall, QrGrade.b);
  });

  test('an unreadable photo grades F', () {
    final blank = FrameView(
      pixels: Uint8List(100 * 100),
      width: 100,
      height: 100,
    );
    expect(gradePrint(blank).overall, QrGrade.f);
    expect(QrGrade.of(0.5, [0.7, 0.55, 0.4, 0.2]).letter, 'C');
  });
}
