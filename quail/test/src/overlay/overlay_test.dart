import 'dart:math';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const String _text = 'https://example.com/overlay/0052';

FrameView _view(({Uint8List gray, int width}) r) =>
    FrameView(pixels: r.gray, width: r.width, height: r.width);

void main() {
  setUpAll(useCore);
  late final code = const QrEncoder().encode(_text);

  test('stacked, dark modules turn black and light ones half black', () {
    final o = overlayCode(code, random: Random(1));
    for (var my = 0; my < o.cells; my++) {
      for (var mx = 0; mx < o.cells; mx++) {
        final (cx, cy) = (mx - o.quietZone, my - o.quietZone);
        final dark =
            cx >= 0 &&
            cy >= 0 &&
            cx < code.size &&
            cy < code.size &&
            code.isDark(cx, cy);
        var (one, two, both) = (0, 0, 0);
        for (var i = 0; i < 4; i++) {
          final x = 7 + 2 * mx + (i & 1);
          final y = 7 + 2 * my + (i >> 1);
          final (a, b) = (o.isBlack(1, x, y), o.isBlack(2, x, y));
          one += a ? 1 : 0;
          two += b ? 1 : 0;
          both += a || b ? 1 : 0;
        }
        expect((one, two, both), (2, 2, dark ? 4 : 2));
      }
    }
  });

  test('the stack reads, a share alone does not', () {
    final o = overlayCode(code);
    expect(readOverlay(_view(o.stack(scale: 2))), _text);
    expect(readOverlay(_view(o.stack(scale: 2, dx: 0.5))), _text);
    expect(readOverlay(_view(o.stack(scale: 2, dx: 2))), isNull);
    for (final share in [1, 2]) {
      expect(readOverlay(_view(o.rasterize(share, scale: 2))), isNull);
    }
  });

  test('a seed repeats the shares, the default never does', () {
    final a = overlayCode(code, random: Random(4));
    final b = overlayCode(code, random: Random(4));
    expect(a.first, b.first);
    expect(a.second, b.second);
    expect(overlayCode(code).first, isNot(overlayCode(code).first));
  });

  test('the SVG is black on clear with the marks in the corners', () {
    final o = overlayCode(code, quietZone: 2, random: Random(2));
    final svg = overlaySvg(o, 2, subpixelMm: 0.25);
    expect(o.side, 2 * (code.size + 4) + 14);
    expect(svg, contains('viewBox="0 0 ${o.side} ${o.side}"'));
    expect(svg, contains('width="${o.side * 0.25}mm"'));
    expect('<path '.allMatches(svg), hasLength(1));
    expect(svg, isNot(contains('<rect')));
    for (final share in [1, 2]) {
      expect(o.isBlack(share, 3, 0), isTrue);
      expect(o.isBlack(share, 0, 3), isTrue);
      expect(o.isBlack(share, o.side - 4, o.side - 1), isTrue);
      expect(o.isBlack(share, 0, 0), isFalse);
    }
    final r = o.rasterize(1, scale: 3);
    expect(r.width, o.side * 3);
    expect(r.gray.toSet(), {0, 255});
  });
}
