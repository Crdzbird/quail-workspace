import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/widget/quail_code_state.dart';

import 'helpers/capture.dart';

const _data = 'https://example.com/logo/embed';

Future<ui.Image> _leftHalf() {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(
    const Rect.fromLTWH(0, 0, 32, 64),
    Paint()..color = const Color(0xFF00AA00),
  );
  return recorder.endRecording().toImage(64, 64);
}

int _hidden(WidgetTester tester) => tester
    .state<QuailCodeState>(find.byType(QuailCode))
    .memo
    .scene!
    .hidden!
    .fold(0, (n, m) => n + m);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump();
  }
}

Widget _code(
  ImageProvider image, {
  bool follow = true,
  bool tint = false,
  QuailMotion? motion,
}) => frame(
  QuailCode(
    data: _data,
    brushes: const QuailBrushes(foreground: SolidBrush(Color(0xFF3050C0))),
    motion: motion,
    logo: QuailLogo(
      image: image,
      spec: const QrLogo.share(0.25),
      followArtwork: follow,
      tint: tint,
    ),
  ),
);

void main() {
  testWidgets('the code wraps the visible artwork and still reads', (
    tester,
  ) async {
    final png = await tester.runAsync(
      () async => await pngOf(await _leftHalf()),
    );
    final image = MemoryImage(png!);
    const motion = QuailMotion();
    await tester.pumpWidget(_code(image, follow: false, motion: motion));
    await _settle(tester);
    await tester.pump(const Duration(seconds: 3));
    final box = _hidden(tester);
    await tester.pumpWidget(_code(image, motion: motion));
    await _settle(tester);
    final state = tester.state<QuailCodeState>(find.byType(QuailCode));
    expect(state.artwork.cells, isNotNull);
    expect(_hidden(tester), lessThan(box));
    expect(state.motion.transition, isNull);
    expect(await decodeCapture(tester), _data);
  });

  testWidgets('a tinted logo takes the data brush', (tester) async {
    final png = await tester.runAsync(
      () async => await pngOf(await solidImage(0xFF00AA00)),
    );
    await tester.pumpWidget(_code(MemoryImage(png!), tint: true));
    await _settle(tester);
    final c = (await tester.runAsync(() => captureGray(tester)))!;
    final centre = c.gray[(c.height ~/ 2) * c.width + c.width ~/ 2];
    expect(centre, closeTo(0.299 * 0x30 + 0.587 * 0x50 + 0.114 * 0xC0, 6));
  });

  test('a share logo avoids alignment patterns when it can', () {
    for (final share in [0.26, 0.3, 0.32]) {
      final scene = buildScene(
        data: _data,
        logo: QrLogo.share(share, shape: LogoShape.circle),
      );
      final solved = solveLogo(
        scene.code,
        QrLogo(
          width: scene.logoRect!.width / 1024,
          height: scene.logoRect!.height / 1024,
          shape: LogoShape.circle,
        ),
      );
      expect(solved.keptAlignment, 0, reason: '$share');
    }
  });
}
