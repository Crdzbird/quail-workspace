import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

void main() {
  testWidgets('paints the logo inside its rect', (tester) async {
    final png = await tester.runAsync(
      () async => await pngOf(await solidImage(0xFF00FF00)),
    );
    await tester.pumpWidget(
      frame(
        QuailCode(
          data: 'logo pixels',
          encodeOptions: const EncodeOptions(ecc: EccLevel.high),
          logo: QuailLogo(
            image: MemoryImage(png!),
            spec: const QrLogo(width: 5, height: 5),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    final capture = await tester.runAsync(() => captureGray(tester));
    final c = capture!;
    final centre = c.gray[(c.height ~/ 2) * c.width + c.width ~/ 2];
    expect(centre, inInclusiveRange(140, 170));
  });
}
