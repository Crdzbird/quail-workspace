import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/simulate/gray.dart';
import 'package:quail/src/simulate/resample.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const String _far = 'https://example.com/far';
const String _near = 'https://example.com/near';

Set<String?> _texts(Gray g) => decodeFrame(
  FrameView(pixels: g.px, width: g.w, height: g.h),
  pipeline: QrReadPipeline.stillImage,
).results.map((r) => r.text).toSet();

Gray _crop(Gray g, int left, int side) {
  final px = Uint8List(side * side);
  for (var y = 0; y < side; y++) {
    px.setRange(y * side, y * side + side, g.px, (left + y) * g.w + left);
  }
  return (px: px, w: side, h: side);
}

void main() {
  setUpAll(useCore);
  late final nested = nestCodes(_far, _near);

  test('the outer code is level H with its centre cleared by the solver', () {
    final n = nested;
    expect(n.outer.ecc, EccLevel.high);
    expect((n.outer.version, n.box), (4, 7));
    expect(n.innerPitch, closeTo(7 / 29, 1e-12));
    var cleared = 0;
    for (var y = 0; y < n.outer.size; y++) {
      for (var x = 0; x < n.outer.size; x++) {
        final inBox = [
          x,
          y,
        ].every((c) => c >= n.boxStart && c < n.boxStart + 7);
        expect(n.hidden[y * n.outer.size + x] == 1, inBox);
        cleared += n.hidden[y * n.outer.size + x];
        if (!inBox) {
          expect(n.darkAt(x + 0.5, y + 0.5), n.outer.isDark(x, y));
        }
      }
    }
    expect(cleared, 49);
    final first = n.boxStart + 2.5 * n.innerPitch;
    expect(n.darkAt(first, first), n.inner.isDark(0, 0));
    expect(n.darkAt(n.boxStart + 0.1, n.boxStart + 0.1), isFalse);
  });

  test('shrunk, only the outer reads; cropped, only the inner', () {
    final r = nested.rasterize(16);
    final g = (px: r.gray, w: r.width, h: r.height);
    expect(_texts(g), containsAll([_far, _near]));
    expect(_texts(shrink(g, 3 / 16)), {_far});
    final crop = _crop(g, (4 + nested.boxStart - 1) * 16, (7 + 2) * 16);
    expect(_texts(crop), {_near});
    expect(_texts(shrink(crop, 0.5)), {_near});
  });

  test('the SVG carries every run in millimetres', () {
    final svg = nested.toSvg(moduleMm: 1.5);
    final side = (nested.outer.size + 8) * 1.5;
    expect(svg, contains('width="${side}mm"'));
    expect(
      'M'.allMatches(svg.split(' d="').last),
      hasLength(nested.darkRuns().length),
    );
  });

  test('versions are chosen by share, and centres with alignment refused', () {
    final big = nestCodes(_far, _near, minShare: 0.3);
    expect((big.outer.version, big.box), (6, 13));
    expect(nestCodes(_far, _near, outerVersion: 5).box, 9);
    expect(() => nestCodes(_far, _near, outerVersion: 7), throwsArgumentError);
    expect(() => nestCodes(_far, _near, minShare: 0.5), throwsArgumentError);
  });
}
