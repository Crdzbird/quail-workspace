import 'dart:convert';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  const text = 'https://example.com/verifier';
  final code = const QrEncoder().encode(text);

  test('a rendered code reads back as its payload', () {
    final geometry = const QrRenderer().geometry(code);
    final result = const QrVerifier().verifyText(geometry, text);
    expect(result.supported, isTrue);
    expect(result.read, isTrue);
    expect(result.matches, isTrue);
  });

  test('another payload does not match', () {
    final geometry = const QrRenderer().geometry(code);
    final result = const QrVerifier().verify(geometry, utf8.encode('other'));
    expect(result.read, isTrue);
    expect(result.matches, isFalse);
  });

  test('styled codes inside the envelope verify at three pixels', () {
    const style = QrStyle(
      data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5),
      finderFrame: EyeStyle(shape: EyeShape.rounded),
      finderBall: EyeStyle(shape: EyeShape.circle),
      quietZone: 2,
    );
    expect(const QrSafeEnvelope().check(style), isEmpty);
    final geometry = const QrRenderer(style: style).geometry(code);
    expect(
      const QrVerifier(pixelsPerModule: 3).verifyText(geometry, text).matches,
      isTrue,
    );
  });

  test('verifies on an isolate', () async {
    final geometry = const QrRenderer().geometry(code);
    final result = await const QrVerifier().verifyInBackground(
      geometry,
      utf8.encode(text),
    );
    expect(result.matches, isTrue);
  });
}
