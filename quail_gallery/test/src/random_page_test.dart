import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_gallery/src/random/random_page.dart';

void main() {
  testWidgets('the random page re-rolls and shows the Dart call', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: RandomPage())),
    );
    expect(find.textContaining('toRandomQuailCode'), findsOneWidget);
    final before = find.textContaining('seed ').evaluate().first.widget as Text;
    await tester.tap(find.text('Re-roll'));
    await tester.pump();
    final after = find.textContaining('seed ').evaluate().first.widget as Text;
    expect(after.data, isNot(before.data));
  });
}
