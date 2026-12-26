import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// Paints codes with logos side by side for review:
/// `flutter test tool/logo_looks_test.dart` writes `build/logo_looks.png`
/// in the workspace root.
void main() {
  testWidgets('logos', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final mark = MemoryImage(File('../brand/logo.png').readAsBytesSync());
    final icon = MemoryImage(File('../brand/icon.png').readAsBytesSync());
    const data = 'https://pub.dev/packages/quail_flutter';
    QuailCode code(QrStyle style, QuailLogo logo, [QrBrush? brush]) =>
        QuailCode(
          data: data,
          style: style,
          brushes: QuailBrushes(
            foreground: brush ?? const SolidBrush(Color(0xFF22303C)),
          ),
          logo: logo,
        );
    final codes = [
      code(
        const QrStyle(),
        QuailLogo(image: mark, spec: const QrLogo.share(0.28)),
      ),
      code(
        const QrStyle(
          data: ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
        ),
        QuailLogo(
          image: icon,
          spec: const QrLogo.share(
            0.28,
            shape: LogoShape.roundedRect,
            cornerRadius: 0.22,
          ),
        ),
      ),
      code(
        const QrStyle(data: ModuleStyle(shape: ModuleShape.liquid)),
        QuailLogo(
          image: icon,
          spec: const QrLogo.share(0.3, shape: LogoShape.circle),
        ),
        const LinearGradientBrush(
          colors: [Color(0xFF22303C), Color(0xFFC4572A)],
        ),
      ),
      code(
        const QrStyle(
          data: ModuleStyle(shape: ModuleShape.rounded, scale: 0.9),
          finderFrame: EyeStyle(shape: EyeShape.squircle),
          finderBall: EyeStyle(shape: EyeShape.squircle),
        ),
        QuailLogo(image: mark, spec: const QrLogo.share(0.3)),
      ),
      code(
        const QrStyle(
          data: ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
        ),
        QuailLogo(image: mark, spec: const QrLogo.share(0.3), tint: true),
        const LinearGradientBrush(
          colors: [Color(0xFF22303C), Color(0xFFC4572A)],
        ),
      ),
      code(
        const QrStyle(),
        QuailLogo(
          image: mark,
          spec: const QrLogo.share(0.28),
          followArtwork: false,
        ),
      ),
    ];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: const Key('looks'),
          child: ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: Wrap(
              children: [
                for (final c in codes)
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: SizedBox(width: 380, height: 380, child: c),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      for (final i in [mark, icon]) {
        await precacheImage(i, tester.element(find.byType(Wrap)));
      }
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    await tester.pump();
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('looks')),
      );
      final image = await boundary.toImage();
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('../build/logo_looks.png')
          .writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}
