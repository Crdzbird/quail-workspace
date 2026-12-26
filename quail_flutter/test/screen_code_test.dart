import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

const String _text = 'https://example.com/screen/0053';

Future<Uint8List> _shot(WidgetTester tester) async =>
    (await tester.runAsync(() => captureGray(tester)))!.gray;

Widget _code({required bool flickering}) => frame(
  QuailScreenCode(
    code: const QrEncoder(options: EncodeOptions(ecc: EccLevel.high))
        .encode(_text),
    flickering: flickering,
  ),
  size: 328,
);

void main() {
  testWidgets('at 120 Hz the frames alternate and their change reads', (
    tester,
  ) async {
    await tester.pumpWidget(_code(flickering: false));
    expect((await _shot(tester)).toSet(), {128});
    await tester.pumpWidget(_code(flickering: true));
    expect((await _shot(tester)).toSet(), {128});
    final shots = <Uint8List>[];
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(microseconds: 8333));
      shots.add(await _shot(tester));
    }
    expect(shots[1], isNot(shots[2]));
    expect(shots[1], shots[3]);
    expect({...shots[1], ...shots[2]}, {119, 128, 136});
    expect(readScreenCode(shots.sublist(1), 328, 328), _text);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('at 60 Hz it holds the steady grey', (tester) async {
    await tester.pumpWidget(_code(flickering: true));
    final shots = <Uint8List>[];
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(microseconds: 16667));
      shots.add(await _shot(tester));
    }
    expect(shots.every((s) => s.toSet().length == 1), isTrue);
    expect(readScreenCode(shots, 328, 328), isNull);
    await tester.pumpWidget(_code(flickering: false));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a swing past the limit is refused', (tester) async {
    await tester.pumpWidget(
      frame(QuailScreenCode(code: const QrEncoder().encode(_text), delta: 20)),
    );
    expect(tester.takeException(), isArgumentError);
  });
}
