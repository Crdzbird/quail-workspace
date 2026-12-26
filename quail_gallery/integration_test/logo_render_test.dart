import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

const _data = 'https://example.com/quail/logo';

const _key = Key('code');

Future<String?> _decode(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_key));
  final image = await boundary.toImage();
  final rgba = (await image.toByteData())!.buffer.asUint8List();
  final gray = Uint8List(image.width * image.height);
  for (var i = 0; i < gray.length; i++) {
    gray[i] =
        (rgba[4 * i] * 299 + rgba[4 * i + 1] * 587 + rgba[4 * i + 2] * 114) ~/
        1000;
  }
  final scan = decodeFrame(
    FrameView(pixels: gray, width: image.width, height: image.height),
  );
  return scan.results.where((r) => r.isValid).firstOrNull?.text;
}

/// Logos that the code wraps (ADR 0031) render and read back on this
/// device's renderer, as the gallery draws them.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (final (name, logo) in [
    (
      'wraps the artwork',
      const QuailLogo(
        image: AssetImage('assets/mark.png'),
        spec: QrLogo.share(0.28),
      ),
    ),
    (
      'tinted',
      const QuailLogo(
        image: AssetImage('assets/mark.png'),
        spec: QrLogo.share(0.28),
        tint: true,
      ),
    ),
    (
      'rounded tile',
      const QuailLogo(
        image: AssetImage('assets/logo.png'),
        spec: QrLogo.share(0.25, shape: LogoShape.roundedRect),
      ),
    ),
  ]) {
    testWidgets('a logo code decodes on this renderer ($name)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: RepaintBoundary(
              key: _key,
              child: SizedBox.square(
                dimension: 320,
                child: QuailCode(
                  data: _data,
                  style: const QrStyle(
                    data: ModuleStyle(shape: ModuleShape.circle, scale: 0.9),
                  ),
                  brushes: const QuailBrushes(
                    foreground: LinearGradientBrush(
                      colors: [Color(0xFF22303C), Color(0xFFC4572A)],
                    ),
                  ),
                  logo: logo,
                ),
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpAndSettle();
      expect(await _decode(tester), _data);
    });
  }
}
