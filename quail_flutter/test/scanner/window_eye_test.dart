import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

void main() {
  const bounds = Rect.fromLTWH(10, 20, 140, 140);

  test('the ADR 0030 eye shapes give windows that fill their bounds', () {
    for (final shape in [
      EyeShape.squircle,
      EyeShape.flower,
      EyeShape.petals,
      EyeShape.dotted,
    ]) {
      final path = WindowShape.fromEye(EyeStyle(shape: shape)).build(bounds);
      final got = path.getBounds();
      expect(got.left, closeTo(bounds.left, 0.01), reason: shape.name);
      expect(got.right, closeTo(bounds.right, 0.01), reason: shape.name);
      expect(path.contains(bounds.center), isTrue, reason: shape.name);
    }
  });

  test('a squircle window keeps its corners out', () {
    final path = WindowShape.fromEye(const EyeStyle(shape: EyeShape.squircle))
        .build(bounds);
    expect(path.contains(bounds.topLeft + const Offset(2, 2)), isFalse);
    expect(path.contains(bounds.centerLeft + const Offset(2, 0)), isTrue);
  });
}
