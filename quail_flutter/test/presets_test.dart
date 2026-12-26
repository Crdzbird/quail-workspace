import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

const _data = 'https://example.com/preset';

void main() {
  test('fifty presets with unique names, inside the envelope', () {
    expect(QrPresets.all, hasLength(50));
    expect(QrPresets.all.map((p) => p.name).toSet(), hasLength(50));
    final code = const QrEncoder().encode(_data);
    for (final p in QrPresets.all) {
      expect(
        QrSafeEnvelope(code: code).check(p.style),
        isEmpty,
        reason: p.name,
      );
      final ratio = brushContrast(p.brushes.foreground, p.background.brush);
      expect(ratio!.ratio, greaterThanOrEqualTo(4.5), reason: p.name);
    }
    expect(QrPresets.named('dots sunset').name, 'dots sunset');
    expect(() => QrPresets.named('nope'), throwsArgumentError);
  });

  testWidgets('every preset reads back', (tester) async {
    final misses = await tester.runAsync(() async {
      final failed = <String>[];
      for (final p in QrPresets.all) {
        final frame = await decodeImageBytes(
          await codePng(p.code(_data), size: 360),
        );
        if (decodeFrame(frame).results.firstOrNull?.text != _data) {
          failed.add(p.name);
        }
      }
      return failed;
    });
    expect(misses, isEmpty);
  });
}
