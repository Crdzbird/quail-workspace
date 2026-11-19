import 'package:quail/src/native/native_encode.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/encode_error_code.dart';
import 'package:quail/src/reference/encode_exception.dart';
import 'package:quail/src/reference/encode_options.dart';
import 'package:quail/src/reference/reference_encoder.dart';
import 'package:quail/src/reference/segment_factory.dart';
import 'package:quail/src/reference/symbol_geometry.dart';
import 'package:test/test.dart';

Matcher _fails(EncodeErrorCode code) =>
    throwsA(isA<EncodeException>().having((e) => e.code, 'code', code));

void main() {
  group('reference and native encoders', () {
    test('reject out of range options', () {
      for (final o in const [
        EncodeOptions(minVersion: 0),
        EncodeOptions(maxVersion: 41),
        EncodeOptions(minVersion: 5, maxVersion: 4),
        EncodeOptions(mask: 8),
        EncodeOptions(mask: -2),
      ]) {
        expect(o.isValid, isFalse);
        expect(
          () => encodeUtf8([0x41], o),
          _fails(EncodeErrorCode.invalidArgument),
        );
        expect(
          () => nativeEncode([0x41], o),
          _fails(EncodeErrorCode.invalidArgument),
        );
      }
    });

    test('reject empty payloads', () {
      const o = EncodeOptions();
      expect(() => encodeUtf8([], o), _fails(EncodeErrorCode.emptyPayload));
      expect(() => encodeBinary([], o), _fails(EncodeErrorCode.emptyPayload));
      expect(
        () => encodeSegments([makeEci(26)], o),
        _fails(EncodeErrorCode.emptyPayload),
      );
      expect(() => nativeEncode([], o), _fails(EncodeErrorCode.emptyPayload));
    });

    test('reject malformed UTF-8 and unpaired surrogates', () {
      const o = EncodeOptions();
      for (final bad in const [
        [0xC0, 0x80],
        [0xE0, 0x80, 0x80],
        [0xED, 0xA0, 0x80],
        [0xF0, 0x80, 0x80, 0x80],
        [0xF4, 0x90, 0x80, 0x80],
        [0xE2, 0x82],
        [0xE2, 0x82, 0x41],
        [0x80],
        [0xFF],
      ]) {
        expect(() => encodeUtf8(bad, o), _fails(EncodeErrorCode.invalidUtf8));
        expect(() => nativeEncode(bad, o), _fails(EncodeErrorCode.invalidUtf8));
      }
      expect(
        () => encodeText('a\uD800b', o),
        _fails(EncodeErrorCode.invalidUtf8),
      );
      expect(encodeText('café \u{1F426}', o).version, 1);
    });

    test('report required and available bits when too long', () {
      const o = EncodeOptions(ecc: EccLevel.high);
      final payload = List.filled(3000, 0x71);
      final expected = isA<EncodeException>()
          .having((e) => e.code, 'code', EncodeErrorCode.capacityExceeded)
          .having((e) => e.requiredBits, 'required', 4 + 16 + 3000 * 8)
          .having(
            (e) => e.capacityBits,
            'capacity',
            numDataCodewords(EccLevel.high, 40) * 8,
          )
          .having((e) => e.toString(), 'text', contains('capacityExceeded'));
      expect(() => encodeUtf8(payload, o), throwsA(expected));
      expect(() => nativeEncode(payload, o), throwsA(expected));
    });

    test('boost the level within the chosen version only when asked', () {
      expect(
        encodeText('1', const EncodeOptions(ecc: EccLevel.low)).ecc,
        EccLevel.high,
      );
      final plain = encodeText(
        '1',
        const EncodeOptions(ecc: EccLevel.low, boostEcc: false),
      );
      expect((plain.ecc, plain.version, plain.size), (EccLevel.low, 1, 21));
    });
  });
}
