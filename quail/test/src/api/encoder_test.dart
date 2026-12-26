import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  group('QrEncoder', () {
    test('encodes text and bytes with the requested options', () {
      const encoder = QrEncoder(
        options: EncodeOptions(ecc: EccLevel.high, boostEcc: false),
      );
      final code = encoder.encode('café \u{1F426}');
      expect((code.version, code.ecc, code.size), (2, EccLevel.high, 25));
      expect(code.isDark(0, 0), isTrue);
      expect(code.isDark(7, 7), isFalse);
      final bytes = encoder.encodeBytes(const [0, 255, 7]);
      expect(bytes.modules, hasLength(bytes.size * bytes.size));
    });

    test('rejects unpaired surrogates, empty and oversized payloads', () {
      const encoder = QrEncoder();
      Matcher fails(EncodeErrorCode code) =>
          throwsA(isA<EncodeException>().having((e) => e.code, 'code', code));
      expect(
        () => encoder.encode('a\uD800'),
        fails(EncodeErrorCode.invalidUtf8),
      );
      expect(() => encoder.encode(''), fails(EncodeErrorCode.emptyPayload));
      expect(
        () => encoder.encodeBytes(List.filled(3000, 1)),
        fails(EncodeErrorCode.capacityExceeded),
      );
    });

    test('encodes on an isolate with the same result', () async {
      const encoder = QrEncoder();
      final text = 'isolate ' * 200;
      final local = encoder.encode(text);
      final remote = await encoder.encodeInBackground(text);
      expect(remote.version, local.version);
      expect(remote.modules, local.modules);
    });
  });
}
