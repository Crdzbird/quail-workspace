import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  test('homography maps the unit square onto the corners', () {
    for (final corners in const [
      [QrPoint(10, 10), QrPoint(110, 10), QrPoint(110, 110), QrPoint(10, 110)],
      [QrPoint(12, 8), QrPoint(98, 20), QrPoint(110, 104), QrPoint(4, 90)],
    ]) {
      final h = QrHomography.fromCorners(corners);
      for (final (i, (u, v)) in [
        (0.0, 0.0),
        (1.0, 0.0),
        (1.0, 1.0),
        (0.0, 1.0),
      ].indexed) {
        final p = h.map(u, v);
        expect(p.x, closeTo(corners[i].x, 1e-9));
        expect(p.y, closeTo(corners[i].y, 1e-9));
      }
    }
    expect(const QrHomography([1, 0, 0, 0, 1, 0, 0, 0, 1]).map(2, 3), (
      x: 2.0,
      y: 3.0,
    ));
  });

  test('smoothing calms jitter and follows motion', () {
    final f = OneEuroFilter();
    var out = 0.0;
    var spread = 0.0;
    for (var i = 0; i < 60; i++) {
      out = f.filter(100 + (i.isEven ? 2.0 : -2.0), i / 30);
      spread = i > 30 ? spread + (out - 100).abs() : spread;
    }
    expect(spread / 29, lessThan(1.5));
    expect(f.filter(5, 1), lessThan(100));
    expect(f.filter(7, 1), 7);
    final s = CornerSmoother();
    const corners = [
      QrPoint(0, 0),
      QrPoint(10, 0),
      QrPoint(10, 10),
      QrPoint(0, 10),
    ];
    expect(s.smooth(corners, Duration.zero).first, (x: 0.0, y: 0.0));
    expect(s.smooth(corners, const Duration(milliseconds: 33))[2], (
      x: 10.0,
      y: 10.0,
    ));
  });
}
