import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

const _data = 'https://example.com/quail/device';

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

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (final style in const [
    QrStyle(),
    QrStyle(data: ModuleStyle(shape: ModuleShape.circle, scale: 0.9)),
    QrStyle(data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5)),
  ]) {
    testWidgets('mid-animation frames decode on this renderer '
        '(${style.data.shape.name})', (tester) async {
      for (final t in [0.0, 0.5]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: RepaintBoundary(
                key: _key,
                child: SizedBox.square(
                  dimension: 300,
                  child: QuailCode(
                    data: _data,
                    style: style,
                    motion: QuailMotion(
                      curve: Curves.linear,
                      effect: const QrModuleEffect(
                        order: QrEffectOrder.radial,
                        look: QrEffectLook.fadeScale,
                        spread: 0.4,
                        floor: QrEffectScannability.scannableFloor,
                      ),
                      driver: AlwaysStoppedAnimation(t),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 300));
        await tester.pump();
        expect(await _decode(tester), _data, reason: 't = $t');
      }
    });
  }
}
