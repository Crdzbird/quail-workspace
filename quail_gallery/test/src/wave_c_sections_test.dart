import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/features/sections_wave_c.dart';

void main() {
  testWidgets('the second wave sections build and show their demos', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: Column(children: waveCSections())),
        ),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
    expect(tester.takeException(), isNull);
    expect(find.textContaining('37. Curved'), findsOneWidget);
    expect(find.textContaining('seen, pre-warped: reads'), findsNWidgets(2));
    expect(find.textContaining('seen, plain: fails'), findsNWidgets(2));
    expect(find.textContaining('38. Nested'), findsOneWidget);
    expect(find.text('far: quail'), findsOneWidget);
    expect(find.text('close: quail_flutter'), findsOneWidget);
    expect(find.textContaining('46. Copy'), findsOneWidget);
    expect(find.textContaining('patch, print: original'), findsOneWidget);
    expect(find.textContaining('patch, copy: copy'), findsOneWidget);
  });
}
