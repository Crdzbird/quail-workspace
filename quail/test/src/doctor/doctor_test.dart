import 'dart:math';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/damage/blot.dart';
import 'package:quail/src/doctor/photo_gray.dart';
import 'package:quail/src/doctor/trial_images.dart';
import 'package:quail/src/simulate/blur.dart';
import 'package:quail/src/simulate/gray.dart';
import 'package:quail/src/simulate/light.dart';
import 'package:quail/src/simulate/resample.dart';
import 'package:quail/src/simulate/warp.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const String _text = 'https://example.com/doctor/0042';

Gray _photo() {
  final code = const QrEncoder().encode(_text);
  final r = const QrRenderer().geometry(code).rasterize(8);
  return padded((px: r.gray, w: r.width, h: r.height), r.width ~/ 4);
}

bool _live(Gray g) => decodeFrame(grayFrame(g)).results.isNotEmpty;

Gray _scratched(Gray g) {
  final px = Uint8List.fromList(g.px);
  final random = Random(3);
  final origin = g.w ~/ 4 + 2;
  while (_live((px: px, w: g.w, h: g.h))) {
    final (x, y) = (random.nextDouble() * 29, random.nextDouble() * 29);
    final ink = random.nextBool() ? 0 : 255;
    if (!((x < 9 || x > 20) && y < 9 || x < 9 && y > 20)) {
      paintBlot(px, g.w, origin + x * 8, origin + y * 8, 12, ink);
    }
  }
  return (px: px, w: g.w, h: g.h);
}

void main() {
  setUpAll(useCore);

  test('a clean photo is healthy', () {
    final g = _photo();
    final rgba = Uint8List.fromList([
      for (final v in g.px) ...[v, v, v, 255],
    ]);
    final d = diagnoseScan(
      FrameView(pixels: rgba, width: g.w, height: g.h, format: .rgba8888),
    );
    expect(d.healthy, isTrue);
    expect((d.text, d.unusedEcc, d.top), (_text, 1.0, null));
  });

  test('each failing photo is diagnosed', () {
    final g = _photo();
    final failing = {
      QrProblem.blurry: blur(g, 4),
      QrProblem.dim: dim(g, 0.06, Random(1)),
      QrProblem.glare: glare(glare(g, 1), 0.5),
      QrProblem.tooSmall: shrink(g, 0.15),
      QrProblem.damaged: _scratched(g),
    };
    for (final MapEntry(key: problem, value: photo) in failing.entries) {
      final d = diagnoseScan(grayFrame(photo));
      expect(d.reads, isFalse, reason: problem.name);
      expect(d.top?.problem, problem, reason: '${d.findings}');
      expect(d.top?.severity, greaterThan(0.9), reason: problem.name);
    }
  });

  test('photos that read but are close to failing are diagnosed', () {
    final g = _photo();
    final close = {
      QrProblem.inverted: invertGray(g),
      QrProblem.mirrored: mirrorGray(g),
      QrProblem.tilted: tilt(g, 70),
      QrProblem.blurry: blur(g, 3),
    };
    for (final MapEntry(key: problem, value: photo) in close.entries) {
      final d = diagnoseScan(grayFrame(photo));
      expect((d.reads, d.text), (true, _text), reason: problem.name);
      expect(d.top?.problem, problem, reason: '${d.findings}');
    }
    final fast = decodeFrame(grayFrame(invertGray(g)), pipeline: .fast);
    expect(fast.results, isEmpty);
  });

  test('an empty photo finds nothing and fixes are plain sentences', () {
    final dark = FrameView(pixels: Uint8List(80 * 80), width: 80, height: 80);
    final d = diagnoseScan(dark);
    expect(d.findings.map((f) => f.problem.name), ['dim', 'notFound']);
    expect(d.top?.fix, QrProblem.dim.fix);
    expect(QrProblem.dim.hint, ScanHint.moreLight);
    for (final p in QrProblem.values) {
      expect(p.fix, matches(RegExp(r'^[A-Z][ -~]+\.$')));
    }
  });
}
