import 'package:flutter_test/flutter_test.dart';

import 'anchor_support.dart';

void main() {
  testWidgets('pins the child onto fake results and follows them', (
    tester,
  ) async {
    final frames = await pumpAnchor(tester);
    expect(find.byKey(pinned), findsNothing);
    frames.value = fakeFrame([(40, 30), (140, 40), (130, 150), (30, 140)]);
    await tester.pump();
    final o = anchorOrigin(tester);
    expect(tester.getTopLeft(find.byKey(pinned)) - o, const Offset(40, 30));
    expect(tester.getTopRight(find.byKey(pinned)) - o, const Offset(140, 40));
    expect(
      tester.getBottomRight(find.byKey(pinned)) - o,
      const Offset(130, 150),
    );
    expect(tester.getBottomLeft(find.byKey(pinned)) - o, const Offset(30, 140));
    frames.value = fakeFrame([(50, 30), (150, 40), (140, 150), (40, 140)]);
    await tester.pump();
    expect(tester.getTopLeft(find.byKey(pinned)) - o, const Offset(45, 30));
    for (var i = 0; i < 4; i++) {
      frames.value = fakeFrame(null);
      await tester.pump();
    }
    expect(find.byKey(pinned), findsNothing);
  });

  testWidgets('a mirrored preview keeps the child readable', (tester) async {
    final frames = await pumpAnchor(tester, mirrored: true);
    frames.value = fakeFrame([(40, 30), (140, 30), (140, 130), (40, 130)]);
    await tester.pump();
    final o = anchorOrigin(tester);
    expect(tester.getTopLeft(find.byKey(pinned)) - o, const Offset(180, 30));
    expect(tester.getTopRight(find.byKey(pinned)) - o, const Offset(280, 30));
  });
}
