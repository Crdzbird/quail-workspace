import 'package:quail/internal.dart';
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
}
