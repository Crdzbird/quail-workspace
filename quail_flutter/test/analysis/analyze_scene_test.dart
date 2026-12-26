import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/analysis/analyze_scene.dart';

void main() {
  final scene = buildScene(data: 'https://example.com/scene');

  test('a black on white code at a good size is ok', () {
    final report = analyzeScene(scene, size: const Size(300, 300));
    expect(report.verdict, QrScanVerdict.ok);
    expect(report.reason(QrScanCheck.contrast)!.value, closeTo(21, 0.01));
    expect(
      report.reason(QrScanCheck.modulePixels)!.value,
      sceneModulePixels(scene, const Size(300, 300), 1),
    );
  });

  test('low contrast and tiny modules are reported', () {
    final report = analyzeScene(
      scene,
      size: const Size(40, 40),
      brushes: const QuailBrushes(foreground: SolidBrush(Color(0xFFAAAAAA))),
    );
    expect(report.verdict, isNot(QrScanVerdict.ok));
    expect(
      report.problems.map((r) => r.check),
      containsAll([QrScanCheck.contrast, QrScanCheck.modulePixels]),
    );
  });

  test('light modules on a dark background are flagged as inverted', () {
    final report = analyzeScene(
      scene,
      size: const Size(300, 300),
      brushes: const QuailBrushes(foreground: SolidBrush(Color(0xFFFFFFFF))),
      background: const QuailBackground(brush: SolidBrush(Color(0xFF000000))),
    );
    expect(report.flags, contains(QrScanFlag.inverted));
  });

  test('gradients count their worst stop', () {
    final report = analyzeScene(
      scene,
      size: const Size(300, 300),
      brushes: const QuailBrushes(
        foreground: LinearGradientBrush(
          colors: [Color(0xFF000000), Color(0xFF999999)],
        ),
      ),
    );
    expect(report.reason(QrScanCheck.contrast)!.value, lessThan(3));
  });

  test('the device pixel ratio scales the module size', () {
    expect(
      sceneModulePixels(scene, const Size(100, 100), 3),
      closeTo(3 * sceneModulePixels(scene, const Size(100, 100), 1), 1e-9),
    );
  });
}
