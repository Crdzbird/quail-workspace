import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/code_check.dart';
import 'package:quail_gallery/src/showcase/code_check_state.dart';

void main() {
  testWidgets('shows the verdict and verifies on request', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CodeCheck(code: QuailCode(data: 'https://example.com/check')),
        ),
      ),
    );
    expect(find.textContaining('ok'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('Verify'));
      final state = tester.state<CodeCheckState>(find.byType(CodeCheck));
      for (var i = 0; i < 200 && state.verified != 'read'; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();
    expect(find.text('read'), findsOneWidget);
  });
}
