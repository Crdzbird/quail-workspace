import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

final class _Brightness extends DisplayBrightness {
  final List<String> calls = [];

  @override
  Future<void> raise() async => calls.add('raise');

  @override
  Future<void> restore() async => calls.add('restore');
}

const _data = 'WIFI:T:WPA;S:quail;P:secret;;';

void main() {
  testWidgets('a display turns the screen up while shown', (tester) async {
    final brightness = _Brightness();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: QuailDisplay(
          code: const QuailCode(data: _data),
          title: 'quail',
          caption: 'Scan to join',
          brightness: brightness,
        ),
      ),
    );
    expect(find.text('quail'), findsOneWidget);
    expect(find.text('Scan to join'), findsOneWidget);
    expect(brightness.calls, ['raise']);
    await tester.pumpWidget(const SizedBox());
    expect(brightness.calls, ['raise', 'restore']);
  });

  testWidgets('a code renders to a PNG that reads back', (tester) async {
    final text = await tester.runAsync(() async {
      final png = await codePng(
        QuailCode(
          data: _data,
          style: const QrStyle(
            data: ModuleStyle(shape: ModuleShape.circle, scale: 0.9),
          ),
          logo: QuailLogo.text('WI-FI'),
        ),
        size: 600,
      );
      final frame = await decodeImageBytes(png);
      return decodeFrame(frame).results.firstOrNull?.text;
    });
    expect(text, _data);
  });
}
