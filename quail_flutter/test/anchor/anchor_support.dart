import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// The key of the pinned child.
const Key pinned = Key('pinned');

/// A frame with one code at [corners], or none when null.
QrScanFrame fakeFrame(List<(int, int)>? corners) => QrScanFrame(
  frameId: 0,
  elapsed: Duration.zero,
  passes: 1,
  detected: corners != null,
  results: [
    if (corners != null)
      QrReadResult(
        text: 'pinned',
        textValid: true,
        charsetGuessed: false,
        rawBytes: Uint8List(0),
        eciBytes: Uint8List(0),
        hasEci: false,
        info: const QrSymbolInfo(
          formatName: 'QR Code',
          format: QrFormat.qrCode,
          symbologyId: ']Q1',
          version: 1,
          ecc: EccLevel.medium,
          mask: 0,
          unusedEcc: 1,
          orientation: 0,
          mirrored: false,
          inverted: false,
          readerInit: false,
          contentType: QrContentType.text,
        ),
        corners: [for (final (x, y) in corners) QrPoint(x, y)],
        error: QrReadError.none,
        errorMessage: '',
        frameId: 0,
      ),
  ],
);

/// Pumps an anchor over a 320 by 240 view and returns its frames.
Future<ValueNotifier<QrScanFrame?>> pumpAnchor(
  WidgetTester tester, {
  bool mirrored = false,
}) async {
  final frames = ValueNotifier<QrScanFrame?>(null);
  final geometry = ValueNotifier<PreviewGeometry?>(
    PreviewGeometry(imageWidth: 320, imageHeight: 240, mirrored: mirrored),
  );
  await tester.pumpWidget(
    Center(
      child: SizedBox(
        width: 320,
        height: 240,
        child: QuailAnchor(
          frames: frames,
          geometry: geometry,
          fit: QrFit.fill,
          size: const Size(50, 50),
          child: const SizedBox.expand(key: pinned),
        ),
      ),
    ),
  );
  return frames;
}

/// Where the anchor's view starts on screen.
Offset anchorOrigin(WidgetTester tester) =>
    tester.getTopLeft(find.byType(QuailAnchor));
