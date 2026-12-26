import 'dart:convert';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/reader/code_geometry.dart';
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
  test('debounce, zoom and the other-lens hint', () {
    final a = ScanHintAdvisor();
    final blurryClose = _frame(results: [_code(300)], sharpness: 0.01);
    expect(a.add(blurryClose), isEmpty);
    expect(a.add(blurryClose), isEmpty);
    expect(a.add(blurryClose), {ScanHint.holdSteady});
    for (var i = 0; i < 5; i++) {
      a.add(blurryClose);
    }
    expect(a.add(blurryClose), contains(ScanHint.tryOtherLens));
    expect(a.add(_frame()), isEmpty);
    a.add(_frame(results: [_code(42)]));
    expect(a.zoom, closeTo(6 / 2, 1e-9));
    a.add(_frame(results: [_code(150)]));
    expect(a.zoom, isNull);
    const policy = QrHintPolicy(holdFrames: 1);
    expect(ScanHintAdvisor(policy: policy).add(_frame(glare: 0.5)), {
      ScanHint.reduceGlare,
    });
    expect(moduleSize(_code(42, version: 2)), closeTo(42 / 25, 1e-9));
    expect(perspectiveRatio(_code(10)), 1);
  });
}
