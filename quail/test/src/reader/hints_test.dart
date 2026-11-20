import 'dart:convert';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

QrReadResult _code(int side, {int version = 1, int skew = 0}) => QrReadResult(
  text: 'x',
  textValid: true,
  charsetGuessed: false,
  rawBytes: Uint8List.fromList(utf8.encode('x')),
  eciBytes: Uint8List(0),
  hasEci: false,
  info: QrSymbolInfo(
    formatName: 'QR Code',
    format: QrFormat.qrCode,
    symbologyId: ']Q1',
    version: version,
    ecc: EccLevel.medium,
    mask: 0,
    unusedEcc: 1,
    orientation: 0,
    mirrored: false,
    inverted: false,
    readerInit: false,
    contentType: QrContentType.text,
  ),
  corners: [
    const QrPoint(0, 0),
    QrPoint(side, 0),
    QrPoint(side + skew, side + skew),
    QrPoint(0, side),
  ],
  error: QrReadError.none,
  errorMessage: '',
  frameId: 0,
);

QrScanFrame _frame({
  List<QrReadResult> results = const [],
  double sharpness = 0.2,
  double contrast = 190,
  double brightness = 180,
  double glare = 0,
}) => QrScanFrame(
  results: results,
  frameId: 0,
  elapsed: Duration.zero,
  passes: 1,
  detected: results.isNotEmpty,
  width: 400,
  height: 400,
  quality: QrFrameQuality(
    sharpness: sharpness,
    contrast: contrast,
    brightness: brightness,
    glare: glare,
  ),
);

Future<void> main() async {
  await useCore();
  test('each condition maps to its hint after the hold frames', () {
    Set<ScanHint> settle(QrScanFrame f) {
      final a = ScanHintAdvisor();
      return [for (var i = 0; i < 3; i++) a.add(f)].last;
    }

    expect(settle(_frame(results: [_code(150)])), isEmpty);
    expect(settle(_frame(results: [_code(42)])), {ScanHint.moveCloser});
    expect(settle(_frame(results: [_code(390)])), {ScanHint.moveBack});
    expect(settle(_frame(results: [_code(150, skew: 40)])), {
      ScanHint.tiltLess,
    });
    expect(settle(_frame(brightness: 20)), {ScanHint.moreLight});
    expect(settle(_frame(contrast: 30)), {ScanHint.moreLight});
    expect(settle(_frame(glare: 0.05)), {ScanHint.reduceGlare});
    expect(settle(_frame(sharpness: 0.01)), {ScanHint.holdSteady});
    expect(settle(_frame()), isEmpty);
  });
}
