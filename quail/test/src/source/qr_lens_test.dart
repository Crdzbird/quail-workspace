import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  test('lenses compare by id, facing and type', () {
    const back = QrLens('0', facing: QrLensFacing.back);
    const same = QrLens('0', facing: QrLensFacing.back);
    const wide = QrLens('0', facing: QrLensFacing.back, type: QrLensType.wide);
    expect(back, same);
    expect(back.hashCode, same.hashCode);
    expect(back == wide, isFalse);
    expect(back.type, QrLensType.unknown);
    expect(wide.toString(), 'QrLens(0, back, wide)');
  });

  test('withCrop keeps the layout and pixels and sets the region', () {
    final frame = FrameView(
      pixels: Uint8List(8 * 4),
      width: 8,
      height: 4,
      rotation: 90,
      frameId: 3,
      timestamp: const Duration(milliseconds: 5),
    );
    const region = QrRect(1, 1, 4, 2);
    final cropped = frame.withCrop(region);
    expect(cropped.crop, region);
    expect(identical(cropped.pixels, frame.pixels), isTrue);
    expect(cropped.rotation, 90);
    expect(cropped.frameId, 3);
    expect(cropped.timestamp, const Duration(milliseconds: 5));
    expect(cropped.withCrop(null).crop, isNull);
  });
}
