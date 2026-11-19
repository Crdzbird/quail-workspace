import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/motion_page.dart';

void main() {
  testWidgets('animates reveals and morphs on demand', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: motionPage())));
    expect(find.byType(QuailCode), findsNWidgets(7));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Next morph'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.textContaining('morph'), findsWidgets);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox());
  });
}
