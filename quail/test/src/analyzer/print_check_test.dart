import 'dart:math' as math;

import 'package:quail/quail.dart';
import 'package:test/test.dart';

void main() {
  const check = QrPrintCheck();
  final focal = 640 / math.tan(35 * math.pi / 180);

  test('a phone reads 3 pixels per module from the printed width', () {
    expect(QrCamera.phone.focalPixels, closeTo(focal, 1e-9));
    final width = check.minimumWidth(33, distance: 300);
    expect(width, closeTo(33 * 3 * 300 / focal, 1e-9));
    expect(width, inInclusiveRange(30, 35));
    expect(check.maximumDistance(33, width: width), closeTo(300, 1e-9));
  });

  test('a code too big for the frame does not read up close', () {
    expect(
      check.maximumWidth(distance: 100),
      closeTo(0.9 * 720 * 100 / focal, 1e-9),
    );
    expect(check.minimumDistance(width: 70.9), closeTo(100, 0.1));
    expect(check.reads(33, width: 40, distance: 300), isTrue);
    expect(check.reads(33, width: 20, distance: 300), isFalse);
    expect(check.reads(33, width: 300, distance: 300), isFalse);
  });

  test('a printer adds its own smallest module', () {
    const printed = QrPrintCheck(printDpi: 300);
    expect(
      printed.minimumWidth(33, distance: 40),
      closeTo(33 * 2 / 300 * 25.4, 1e-9),
    );
    expect(
      printed.minimumWidth(33, distance: 300),
      check.minimumWidth(33, distance: 300),
    );
    expect(const QrCamera(fieldOfView: 50), isNot(QrCamera.phone));
  });
}
