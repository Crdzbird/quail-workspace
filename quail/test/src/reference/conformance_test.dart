import 'package:quail/src/reference/codewords.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/eci_policy.dart';
import 'package:quail/src/reference/encode_options.dart';
import 'package:quail/src/reference/kanji_segment.dart';
import 'package:quail/src/reference/reference_encoder.dart';
import 'package:quail/src/reference/segment_factory.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

String _bits(List<bool> bits) => bits.map((b) => b ? '1' : '0').join();

String _hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

Future<void> main() async {
  await useCore();
  test('numeric example of section 7.4.3', () {
    expect(
      _bits(makeNumeric('01234567'.codeUnits).bits),
      '000000110001010110011000011',
    );
  });

  test('alphanumeric example of section 7.4.4', () {
    expect(
      _bits(makeAlphanumeric('AC-42'.codeUnits).bits),
      '0011100111011100111001000010',
    );
  });

  test('Annex I version 1-M data and error correction codewords', () {
    final data = dataCodewords(
      [makeNumeric('01234567'.codeUnits)],
      1,
      EccLevel.medium,
    );
    expect(_hex(data), '10200c566180ec11ec11ec11ec11ec11');
    expect(
      _hex(interleavedCodewords(data, 1, EccLevel.medium).sublist(16)),
      'a524d4c1ed36c7872c55',
    );
  });

  test('Table 7 capacities at versions 1 and 40', () {
    const cases = [
      (EccLevel.low, 1, 41, 25, 17),
      (EccLevel.high, 1, 17, 10, 7),
      (EccLevel.low, 40, 7089, 4296, 2953),
      (EccLevel.high, 40, 3057, 1852, 1273),
    ];
    for (final (ecc, v, numeric, alnum, byte) in cases) {
      final o = EncodeOptions(
        ecc: ecc,
        minVersion: v,
        maxVersion: v,
        boostEcc: false,
        eci: EciPolicy.never,
      );
      for (final (char, max) in [('7', numeric), ('Q', alnum), ('q', byte)]) {
        expect(encodeText(char * max, o).version, v);
        expect(() => encodeText(char * (max + 1), o), throwsException);
      }
    }
  });

  test('ECI designators use one, two or three bytes', () {
    expect(makeEci(26).bits, hasLength(8));
    expect(makeEci(1000).bits, hasLength(16));
    expect(makeEci(100000).bits, hasLength(24));
  });

  test('Kanji segments from Shift JIS', () {
    final kanji = makeKanji(const [0x93, 0x5F, 0xE4, 0xAA])!;
    expect((kanji.numChars, kanji.bits.length), (2, 26));
    expect(_bits(kanji.bits.sublist(0, 13)), '0110110011111');
    expect(makeKanji(const [0x93]), isNull);
    expect(makeKanji(const [0x41, 0x41]), isNull);
    expect(makeKanji(const [0x93, 0x7F]), isNull);
    expect(makeKanji(const [0x93, 0x3F]), isNull);
    expect(makeKanji(const [0x93, 0xFD]), isNull);
    final symbol = encodeSegments([kanji], const EncodeOptions());
    expect(symbol.version, 1);
  });
}
