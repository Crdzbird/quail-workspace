import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

const Size _box = Size(120, 80);

const List<Offset> _boxCorners = [
  Offset.zero,
  Offset(120, 0),
  Offset(120, 80),
  Offset(0, 80),
];

Offset _cross(List<Offset> q) {
  final (a, b, c, d) = (q[0], q[2], q[1], q[3]);
  final t =
      ((c.dx - a.dx) * (d.dy - c.dy) - (c.dy - a.dy) * (d.dx - c.dx)) /
      ((b.dx - a.dx) * (d.dy - c.dy) - (b.dy - a.dy) * (d.dx - c.dx));
  return a + (b - a) * t;
}

void main() {
  test('the matrix maps the box corners exactly onto the code corners', () {
    const quads = [
      [Offset(10, 20), Offset(130, 20), Offset(130, 100), Offset(10, 100)],
      [Offset(40, 30), Offset(170, 50), Offset(160, 190), Offset(30, 170)],
      [Offset(200, 40), Offset(260, 120), Offset(180, 180), Offset(120, 100)],
      [Offset(50, 50), Offset(150, 70), Offset(150, 130), Offset(50, 150)],
    ];
    for (final q in quads) {
      final m = anchorMatrix(q, _box);
      for (var i = 0; i < 4; i++) {
        final p = MatrixUtils.transformPoint(m, _boxCorners[i]);
        expect((p - q[i]).distance, lessThan(1e-9), reason: '$q $i');
      }
      final centre = MatrixUtils.transformPoint(m, _box.center(Offset.zero));
      expect((centre - _cross(q)).distance, lessThan(1e-9));
    }
  });

  test('a degenerate quadrilateral collapses onto its first corner', () {
    const line = [Offset(5, 5), Offset(10, 10), Offset(15, 15), Offset(20, 20)];
    final m = anchorMatrix(line, _box);
    expect(MatrixUtils.transformPoint(m, const Offset(120, 80)), line.first);
    final empty = anchorMatrix(_boxCorners, Size.zero);
    expect(MatrixUtils.transformPoint(empty, const Offset(3, 4)), Offset.zero);
  });

  test('the smoother eases, snaps on jumps and holds briefly', () {
    final s = AnchorSmoother(holdFrames: 2);
    const a = [Offset.zero, Offset(100, 0), Offset(100, 100), Offset(0, 100)];
    final b = [for (final p in a) p + const Offset(10, 0)];
    final far = [for (final p in a) p + const Offset(300, 0)];
    expect(s.add(a), a);
    expect(s.add(b)?.first, const Offset(5, 0));
    expect(s.add(b)?.first, const Offset(7.5, 0));
    expect(s.add(far), far);
    expect(s.add(null), far);
    expect(s.add(null), far);
    expect(s.add(null), isNull);
    expect(s.corners, isNull);
    final still = AnchorSmoother(smoothing: 1);
    expect([still.add(a), still.add(b)].last, b);
  });
}
