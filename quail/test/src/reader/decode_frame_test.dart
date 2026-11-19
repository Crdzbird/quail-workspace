import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import 'reader_support.dart';

void main() {
  test('reads text with metadata and corners', () {
    final frame = renderFrame(
      'https://example.com/read',
      options: const EncodeOptions(ecc: EccLevel.quartile, boostEcc: false),
      frameId: 7,
    );
    final scan = decodeFrame(frame);
    expect(scan.frameId, 7);
    expect(scan.results, hasLength(1));
    final r = scan.results.single;
    expect(r.text, 'https://example.com/read');
    expect(r.textValid, isTrue);
    expect(r.info.ecc, EccLevel.quartile);
    expect(r.info.format?.label, 'QR Code');
    expect(r.info.symbologyId, startsWith(']Q'));
    expect(r.info.mask, inInclusiveRange(0, 7));
    expect(r.info.unusedEcc, inInclusiveRange(0, 1));
    expect(r.corners, hasLength(4));
    expect(r.corners.first.x, closeTo(16, 2));
  });

  test('round-trips UTF-8, CJK, emoji and binary payloads', () {
    for (final text in [
      'Grüße',
      '二维码の読み取り',
      'QR \u{1F426}\u{200D}\u{2B1B} quail',
      'a' * 1000,
    ]) {
      expect(decodeFrame(renderFrame(text)).results.single.text, text);
    }
    final bytes = Uint8List.fromList([0, 255, 128, 7, 200, 1]);
    final code = const QrEncoder().encodeBytes(bytes);
    final raster = const QrRenderer().geometry(code).rasterize(4);
    final scan = decodeFrame(
      FrameView(
        pixels: raster.gray,
        width: raster.width,
        height: raster.height,
      ),
    );
    expect(scan.results.single.rawBytes, bytes);
    expect(scan.results.single.text, isNull);
    expect(scan.results.single.textValid, isFalse);
    final guessed = decodeFrame(
      FrameView(
        pixels: raster.gray,
        width: raster.width,
        height: raster.height,
      ),
      charsetFallback: true,
    ).results.single;
    expect(guessed.charsetGuessed, isTrue);
    expect(guessed.text, isNotNull);
  });

  test('reads RGBA and BGRA with padded rows, crop and rotation', () {
    final gray = renderFrame('pixels');
    for (final format in [QrPixelFormat.rgba8888, QrPixelFormat.bgra8888]) {
      final rgba = toRgba(gray.pixels, gray.width, gray.height, pad: 8);
      final frame = FrameView(
        pixels: rgba,
        width: gray.width,
        height: gray.height,
        rowStride: gray.width * 4 + 8,
        format: format,
        rotation: 90,
        crop: QrRect(2, 2, gray.width - 4, gray.height - 4),
      );
      expect(decodeFrame(frame).results.single.text, 'pixels');
    }
  });

  test('blank frames find nothing; still-image pipeline runs every pass', () {
    final blank = FrameView(
      pixels: Uint8List(100 * 100)..fillRange(0, 10000, 255),
      width: 100,
      height: 100,
    );
    final scan = decodeFrame(blank, pipeline: QrReadPipeline.stillImage);
    expect(scan.results, isEmpty);
    expect(scan.detected, isFalse);
    expect(scan.passes, 3);
    expect(decodeFrame(blank).passes, 1);
  });

  test('bad frames throw a QuailException, not a crash', () {
    final bad = FrameView(pixels: Uint8List(10), width: 100, height: 100);
    expect(() => decodeFrame(bad), throwsA(isA<QuailException>()));
  });
}
