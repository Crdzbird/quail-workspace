import 'dart:math';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/simulate/blur.dart';
import 'package:quail/src/simulate/gray.dart';
import 'package:quail/src/simulate/light.dart';
import 'package:quail/src/simulate/resample.dart';
import 'package:quail/src/simulate/warp.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const String _text = 'https://example.com/ticket/0042';

Gray _checker() {
  final px = Uint8List(64 * 64);
  for (var i = 0; i < px.length; i++) {
    px[i] = ((i % 64) ~/ 8 + (i ~/ 64) ~/ 8).isEven ? 0 : 255;
  }
  return (px: px, w: 64, h: 64);
}

double _mean(Gray g) => g.px.reduce((a, b) => a + b) / g.px.length;

void main() {
  setUpAll(useCore);

  test('image operations keep what they should', () {
    final g = _checker();
    expect(_mean(blur(g, 2)), closeTo(_mean(g), 2));
    expect(blur(g, 0).px, g.px);
    final small = shrink(g, 0.25);
    expect((small.w, small.h), (16, 16));
    expect(small.px[0], 0);
    expect(small.px[2], 255);
    final flat = tilt(g, 0);
    var off = 0;
    for (var i = 0; i < g.px.length; i++) {
      off += (flat.px[i] - g.px[i]).abs() > 8 ? 1 : 0;
    }
    expect(off, 0);
    expect(dim(g, 0.5, Random(1), noise: 0).px.reduce(max), 128);
  });

  test('a plain code reads under mild conditions and fails under harsh', () {
    final code = const QrEncoder().encode(_text);
    final sim = simulateScan(code, _text);
    for (final c in QrCondition.values) {
      expect(sim.reads[c]!.first, isTrue, reason: c.name);
      expect(sim.limitOf(c), isNotNull, reason: c.name);
    }
    expect(sim.reads[QrCondition.blur]!.last, isFalse);
    expect(sim.reads[QrCondition.dim]!.last, isFalse);
    expect(simulateScan(code, _text, conditions: {QrCondition.dim}).reads, {
      QrCondition.dim: sim.reads[QrCondition.dim],
    });
  });

  test('the limit stops at the first failure', () {
    const sim = QrSimulation({
      QrCondition.tilt: [true, true, false, true],
      QrCondition.blur: [false, true],
    });
    expect(sim.limitOf(QrCondition.tilt), 15);
    expect(sim.limitOf(QrCondition.blur), isNull);
    expect(sim.limitOf(QrCondition.glare), isNull);
  });
}
