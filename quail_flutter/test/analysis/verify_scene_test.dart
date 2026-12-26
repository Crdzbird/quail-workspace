import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

const _data = 'https://example.com/verify-scene';

void main() {
  testWidgets('a painted scene reads back as its payload', (tester) async {
    final scene = buildScene(
      data: _data,
      style: const QrStyle(
        data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5),
        silhouette: QrSilhouette.circle,
      ),
    );
    final result = await tester.runAsync(
      () => verifyScene(
        scene,
        utf8.encode(_data),
        brushes: const QuailBrushes(
          foreground: LinearGradientBrush(
            colors: [Color(0xFF0B3D91), Color(0xFF6A0DAD)],
          ),
        ),
      ),
    );
    expect(result!.matches, isTrue);
    expect(result.read, isTrue);
  });

  testWidgets('colours too faint to read do not verify', (tester) async {
    final scene = buildScene(data: _data);
    final result = await tester.runAsync(
      () => verifyScene(
        scene,
        utf8.encode(_data),
        brushes: const QuailBrushes(foreground: SolidBrush(Color(0xFFFCFCFC))),
      ),
    );
    expect(result!.matches, isFalse);
  });

  testWidgets('QuailCode reports drawing outside the envelope once', (
    tester,
  ) async {
    final seen = <List<QrEnvelopeViolation>>[];
    final saved = Quail.onEnvelopeWarning;
    addTearDown(() => Quail.onEnvelopeWarning = saved);
    Quail.onEnvelopeWarning = (subject, violations) {
      if (subject == 'QuailCode') {
        seen.add(violations);
      }
    };
    const code = QuailCode(
      data: _data,
      brushes: QuailBrushes(foreground: SolidBrush(Color(0xFF999999))),
      buildInBackground: false,
    );
    await tester.pumpWidget(
      const Directionality(textDirection: TextDirection.ltr, child: code),
    );
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(width: 200, child: code),
      ),
    );
    expect(seen, [
      [QrEnvelopeViolation.contrast],
    ]);
  });
}
