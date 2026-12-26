import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

void main() {
  testWidgets('the payload changes on each window, on time', (tester) async {
    var now = DateTime.utc(2027, 1, 15, 10, 0, 3);
    final shown = <String>[];
    await tester.pumpWidget(
      QuailRotatingCode(
        period: const Duration(seconds: 10),
        clock: () => now,
        payloadAt: (t) async => 'T42 ${t.millisecondsSinceEpoch ~/ 10000}',
        builder: (data) {
          shown.add(data);
          return Text(data, textDirection: TextDirection.ltr);
        },
      ),
    );
    await tester.pump();
    expect(find.textContaining('T42 '), findsOneWidget);
    Future<String> after(int seconds) async {
      now = now.add(Duration(seconds: seconds));
      await tester.pump(Duration(seconds: seconds));
      await tester.pump();
      return shown.last;
    }

    final first = shown.last;
    expect(await after(6), first);
    final second = await after(1);
    expect(second, isNot(first));
    expect(await after(9), second);
    expect(await after(1), isNot(second));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('by default it draws a morphing code', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: QuailRotatingCode(
          period: const Duration(seconds: 10),
          payloadAt: (t) async => 'ticket',
        ),
      ),
    );
    await tester.pump();
    final code = tester.widget<QuailCode>(find.byType(QuailCode));
    expect(code.data, 'ticket');
    expect(code.motion, isNotNull);
    await tester.pumpWidget(const SizedBox());
  });
}
